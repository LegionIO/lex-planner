# frozen_string_literal: true

module Legion
  module Extensions
    module Planner
      module Helpers
        # rubocop:disable Legion/HelperMigration/DirectJson, Legion/HelperMigration/DirectCache
        module ContextGatherer
          extend self

          DOC_FILE_NAMES = %w[CLAUDE.md README.md AGENTS.md CONTRIBUTING.md CHANGELOG.md].freeze
          CACHE_PREFIX = 'fleet:context:'
          DEFAULT_TTL = 86_400 # 24 hours

          def gather(repo:, config:, work_item_id:, keywords: [], **)
            context = {
              file_tree:      config[:load_file_tree] ? fetch_file_tree(repo: repo) : [],
              docs:           config[:load_repo_docs] ? fetch_docs(repo: repo) : {},
              relevant_files: fetch_relevant_files(
                repo:      repo,
                keywords:  keywords,
                max_files: config[:max_context_files] || 50
              )
            }

            cache_key = store_context!(work_item_id: work_item_id, context: context)
            context.merge(context_ref: cache_key)
          end

          def store_context!(work_item_id:, context:)
            key = "#{CACHE_PREFIX}#{work_item_id}"
            serialized = json_dump(context)
            cache_set(key, serialized, ttl: DEFAULT_TTL)
            key
          end

          def load_context(context_ref:)
            raw = cache_get(context_ref)
            return nil if raw.nil?

            json_load(raw)
          end

          def doc_file_names
            DOC_FILE_NAMES
          end

          private

          def json_dump(obj)
            Legion::JSON.dump(obj)
          end

          def json_load(str)
            Legion::JSON.load(str)
          end

          def cache_set(key, value, ttl: nil)
            Legion::Cache.set(key, value, ttl: ttl)
          end

          def cache_get(key)
            Legion::Cache.get(key)
          end

          def fetch_file_tree(repo:) # rubocop:disable Lint/UnusedMethodArgument
            # In production, calls lex-github or lex-exec to get the file tree.
            # Stubbed here — implementation depends on WS-01 (lex-exec) and WS-02 (lex-github).
            []
          end

          def fetch_docs(repo:) # rubocop:disable Lint/UnusedMethodArgument
            # In production, fetches CLAUDE.md, README.md, AGENTS.md from the repo.
            # Stubbed here — implementation depends on WS-02 (lex-github).
            {}
          end

          def fetch_relevant_files(repo:, keywords:, max_files:) # rubocop:disable Lint/UnusedMethodArgument
            # In production, searches repo files by keyword relevance.
            # Stubbed here — implementation depends on WS-01/WS-02.
            []
          end
        end
        # rubocop:enable Legion/HelperMigration/DirectJson, Legion/HelperMigration/DirectCache
      end
    end
  end
end
