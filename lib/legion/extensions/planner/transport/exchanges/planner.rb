# frozen_string_literal: true

module Legion
  module Extensions
    module Planner
      module Transport
        module Exchanges
          class Planner < Legion::Transport::Exchange
            def exchange_name
              'lex.planner'
            end

            def exchange_options
              { type: 'topic', durable: true }
            end
          end
        end
      end
    end
  end
end
