# frozen_string_literal: true

RSpec.describe 'Legion::Extensions::Planner::VERSION' do
  it 'is defined' do
    expect(Legion::Extensions::Planner::VERSION).not_to be_nil
  end

  it 'is a valid semver string' do
    expect(Legion::Extensions::Planner::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end
end
