# frozen_string_literal: true

module Legion
  module Extensions
    module Planner
      module Helpers
        module PlanSchema
          module_function

          SCHEMA = {
            type:       :object,
            properties: {
              approach:          { type: :string },
              files_to_modify:   {
                type:  :array,
                items: {
                  type:       :object,
                  properties: {
                    path:   { type: :string },
                    action: { type: :string, enum: %w[modify create delete] },
                    reason: { type: :string }
                  },
                  required:   %i[path action reason]
                }
              },
              files_to_read:     { type: :array, items: { type: :string } },
              test_strategy:     { type: :string },
              estimated_changes: { type: :integer }
            },
            required:   %i[approach files_to_modify test_strategy estimated_changes]
          }.freeze

          def schema
            SCHEMA
          end

          def validate_plan(plan:)
            errors = []
            SCHEMA[:required].each do |field|
              errors << "Missing required field: #{field}" unless plan.key?(field) && !plan[field].nil?
            end

            errors << 'files_to_modify must not be empty' if plan[:files_to_modify].is_a?(Array) && plan[:files_to_modify].empty?

            errors << 'estimated_changes must be an integer' if plan.key?(:estimated_changes) && !plan[:estimated_changes].is_a?(Integer)

            { valid: errors.empty?, errors: errors }
          end
        end
      end
    end
  end
end
