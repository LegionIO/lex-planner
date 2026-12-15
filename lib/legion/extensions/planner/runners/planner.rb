# frozen_string_literal: true

module Legion
  module Extensions
    module Planner
      module Runners
        module Planner
          include Legion::Logging::Helper
          extend self

          def plan(results: nil, work_item: nil, args: nil, **)
            results = json_load(results) if results.is_a?(String)
            work_item ||= results&.dig(:work_item) || args&.dig(:work_item)
            raise ArgumentError, "work_item is nil in #{__method__}" if work_item.nil?

            log.info "[fleet:planner] action=plan_start work_item_id=#{work_item[:work_item_id]}"

            max_iterations = work_item.dig(:config, :planning, :max_iterations) ||
                             Legion::Settings.dig(:fleet, :planning, :max_iterations) || 5

            context = Helpers::ContextGatherer.gather(
              repo:         work_item[:repo],
              config:       work_item[:config][:context] || {},
              work_item_id: work_item[:work_item_id],
              keywords:     extract_keywords(work_item)
            )

            log.info "[fleet:planner] action=context_gathered work_item_id=#{work_item[:work_item_id]} " \
                     "context_ref=#{context[:context_ref]}"

            plan_result = nil
            validation = nil
            max_iterations.times do
              log.info "[fleet:planner] action=llm_plan_generate work_item_id=#{work_item[:work_item_id]}"
              plan_result = generate_plan(work_item: work_item, context: context)
              validation = Helpers::PlanSchema.validate_plan(plan: plan_result)
              break if validation[:valid]
            end

            unless validation[:valid]
              log.warn "[fleet:planner] action=plan_invalid work_item_id=#{work_item[:work_item_id]} " \
                       "errors=#{validation[:errors].first(3).join('; ')}"
              return { success: false, reason: :invalid_plan, errors: validation[:errors],
                       work_item: work_item }
            end

            log.info "[fleet:planner] action=plan_validated work_item_id=#{work_item[:work_item_id]}"

            # HITL Approval Gate: Check if this plan requires human sign-off
            if Legion::Settings.dig(:fleet, :planning, :require_approval) && attempt == 0
              work_item = work_item.merge(
                pipeline: work_item[:pipeline].merge(
                  stage: 'pending_approval',
                  plan: plan_result,
                  context_ref: context[:context_ref],
                  trace: work_item[:pipeline][:trace] + [build_trace_entry]
                )
              )
              log.info "[fleet:planner] action=awaiting_approval work_item_id=#{work_item[:work_item_id]} stage=pending_approval"
              return { success: true, work_item: work_item, awaiting_approval: true }
            end

            work_item = work_item.merge(
              pipeline: work_item[:pipeline].merge(
                stage:       'planned',
                plan:        plan_result,
                context_ref: context[:context_ref],
                trace:       work_item[:pipeline][:trace] + [build_trace_entry]
              )
            )

            log.info "[fleet:planner] action=plan_complete work_item_id=#{work_item[:work_item_id]} stage=planned"
            { success: true, work_item: work_item }
          end

          def gather_context(results: nil, work_item: nil, args: nil, **)
            results = json_load(results) if results.is_a?(String)
            work_item ||= results&.dig(:work_item) || args&.dig(:work_item)
            raise ArgumentError, "work_item is nil in #{__method__}" if work_item.nil?

            context = Helpers::ContextGatherer.gather(
              repo:         work_item[:repo],
              config:       work_item[:config][:context] || {},
              work_item_id: work_item[:work_item_id],
              keywords:     extract_keywords(work_item)
            )

            { success: true, context: context, context_ref: context[:context_ref] }
          end

          private

          def generate_plan(work_item:, context:)
            prompt = build_plan_prompt(work_item: work_item, context: context)
            exclude = build_model_exclusions(work_item)

            response = Legion::LLM::Prompt.dispatch(
              prompt,
              schema:  Helpers::PlanSchema::SCHEMA,
              tools:   [],
              exclude: exclude,
              intent:  { capability: difficulty_to_capability(work_item) }
            )

            json_parse(response.message[:content])
          end

          def json_load(str)
            Legion::JSON.load(str) # rubocop:disable Legion/HelperMigration/DirectJson
          end

          def json_parse(content)
            Legion::JSON.load(content) # rubocop:disable Legion/HelperMigration/DirectJson
          end

          def build_model_exclusions(work_item)
            exclude = {}
            work_item[:pipeline][:trace].each do |t|
              next unless t[:model]

              (exclude[t[:provider]&.to_sym] ||= []) << t[:model]
            end
            exclude.each_value(&:uniq!)
            exclude
          end

          def build_plan_prompt(work_item:, context:)
            <<~PROMPT
              You are a software architect planning an implementation for a coding task.

              ## Work Item
              Title: #{work_item[:title]}
              Description: #{work_item[:description]}
              Source: #{work_item[:source_ref]}
              Language: #{work_item.dig(:repo, :language) || 'unknown'}
              Repository: #{work_item.dig(:repo, :owner)}/#{work_item.dig(:repo, :name)}

              ## Repository Context
              File tree: #{context[:file_tree]&.first(100)&.join("\n") || 'Not available'}
              Documentation: #{context[:docs]&.map { |k, v| "#{k}:\n#{v}" }&.join("\n\n") || 'Not available'}

              ## Task
              Create a detailed implementation plan. Specify which files to modify/create/delete,
              the overall approach, a test strategy, and estimated number of file changes.
            PROMPT
          end

          def extract_keywords(work_item)
            text = "#{work_item[:title]} #{work_item[:description]}"
            text.downcase.scan(/[a-z_]+/).uniq.reject { |w| w.length < 4 }
          end

          def difficulty_to_capability(work_item)
            difficulty = work_item.dig(:config, :estimated_difficulty) || 0.5
            case difficulty
            when 0.0...0.3 then :basic
            when 0.3...0.6 then :moderate
            else :reasoning
            end
          end

          def build_trace_entry
            {
              stage:        'planner',
              node:         node_name,
              model:        nil,
              provider:     nil,
              started_at:   ::Time.now.utc.iso8601,
              completed_at: ::Time.now.utc.iso8601,
              token_usage:  nil
            }
          end

          def node_name
            if defined?(Legion::Settings)
              Legion::Settings.dig(:node, :name) || 'unknown'
            else
              'unknown'
            end
          end
        end
      end
    end
  end
end
