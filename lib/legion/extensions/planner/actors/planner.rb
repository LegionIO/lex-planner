# frozen_string_literal: true

return unless defined?(Legion::Extensions::Actors::Subscription)

module Legion
  module Extensions
    module Planner
      module Actor
        class Planner < Legion::Extensions::Actors::Subscription
          def runner_function
            'plan'
          end

          def check_subtask?
            true
          end

          def generate_task?
            false
          end
        end
      end
    end
  end
end
