# frozen_string_literal: true

require_relative 'planner/version'
require_relative 'planner/helpers/plan_schema'
require_relative 'planner/helpers/spec_parser'
require_relative 'planner/helpers/context_gatherer'
require_relative 'planner/runners/planner'

if defined?(Legion::Transport::Exchange)
  require_relative 'planner/transport/exchanges/planner'
  require_relative 'planner/transport/queues/planner'
end

require_relative 'planner/actors/planner'

module Legion
  module Extensions
    module Planner
      extend Legion::Extensions::Core if defined?(Legion::Extensions::Core)

      def self.llm_required?
        true
      end
    end
  end
end
