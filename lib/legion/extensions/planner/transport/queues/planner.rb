# frozen_string_literal: true

module Legion
  module Extensions
    module Planner
      module Transport
        module Queues
          class Planner < Legion::Transport::Queue
            def queue_name
              'lex.planner.runners.planner'
            end

            def queue_options
              { durable: true }
            end

            def routing_key
              'lex.planner.runners.planner.#'
            end

            def exchange
              Exchanges::Planner
            end
          end
        end
      end
    end
  end
end
