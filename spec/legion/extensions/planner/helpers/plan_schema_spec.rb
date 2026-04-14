# frozen_string_literal: true

RSpec.describe Legion::Extensions::Planner::Helpers::PlanSchema do
  describe '.schema' do
    it 'returns a hash with type :object' do
      expect(described_class.schema[:type]).to eq(:object)
    end

    it 'requires approach field' do
      expect(described_class.schema[:required]).to include(:approach)
    end

    it 'requires files_to_modify field' do
      expect(described_class.schema[:required]).to include(:files_to_modify)
    end

    it 'requires test_strategy field' do
      expect(described_class.schema[:required]).to include(:test_strategy)
    end

    it 'requires estimated_changes field' do
      expect(described_class.schema[:required]).to include(:estimated_changes)
    end

    it 'defines files_to_modify as an array' do
      expect(described_class.schema[:properties][:files_to_modify][:type]).to eq(:array)
    end
  end

  describe '.validate_plan' do
    let(:valid_plan) do
      {
        approach:          'Fix the timeout by increasing default',
        files_to_modify:   [{ path: 'lib/sandbox.rb', action: 'modify', reason: 'Fix timeout' }],
        files_to_read:     ['lib/config.rb'],
        test_strategy:     'Add unit test',
        estimated_changes: 2
      }
    end

    it 'returns valid: true for a well-formed plan' do
      result = described_class.validate_plan(plan: valid_plan)
      expect(result[:valid]).to be true
    end

    it 'returns valid: false when approach is missing' do
      result = described_class.validate_plan(plan: valid_plan.except(:approach))
      expect(result[:valid]).to be false
      expect(result[:errors]).to include(match(/approach/))
    end

    it 'returns valid: false when files_to_modify is empty' do
      result = described_class.validate_plan(plan: valid_plan.merge(files_to_modify: []))
      expect(result[:valid]).to be false
      expect(result[:errors]).to include(match(/files_to_modify/))
    end

    it 'returns valid: false when estimated_changes is not a number' do
      result = described_class.validate_plan(plan: valid_plan.merge(estimated_changes: 'many'))
      expect(result[:valid]).to be false
    end
  end
end
