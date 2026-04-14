# frozen_string_literal: true

RSpec.describe Legion::Extensions::Planner::Helpers::SpecParser do
  describe '.parse' do
    let(:markdown) do
      <<~MD
        # Feature: User Login

        ## Requirements
        - Users can log in with email and password
        - Failed logins return an error message
        - Successful logins return a session token

        ## Acceptance Criteria
        1. POST /login with valid credentials returns 200
        2. POST /login with invalid credentials returns 401
        3. Session token expires after 24 hours

        ## Technical Notes
        Uses BCrypt for password hashing.
      MD
    end

    it 'extracts the title' do
      result = described_class.parse(content: markdown)
      expect(result[:title]).to eq('Feature: User Login')
    end

    it 'extracts sections as a hash' do
      result = described_class.parse(content: markdown)
      expect(result[:sections]).to be_a(Hash)
      expect(result[:sections]).to have_key('Requirements')
      expect(result[:sections]).to have_key('Acceptance Criteria')
      expect(result[:sections]).to have_key('Technical Notes')
    end

    it 'extracts list items from requirements' do
      result = described_class.parse(content: markdown)
      expect(result[:sections]['Requirements']).to match(/email and password/)
    end

    it 'returns empty title for empty content' do
      result = described_class.parse(content: '')
      expect(result[:title]).to be_nil
      expect(result[:sections]).to eq({})
    end

    it 'handles content with no sections' do
      result = described_class.parse(content: '# Just a Title')
      expect(result[:title]).to eq('Just a Title')
      expect(result[:sections]).to eq({})
    end
  end

  describe '.extract_requirements' do
    it 'pulls bullet-pointed items from a requirements section' do
      markdown = "## Requirements\n- Req A\n- Req B\n\n## Other\nStuff"
      result = described_class.extract_requirements(content: markdown)
      expect(result).to contain_exactly('Req A', 'Req B')
    end

    it 'returns empty array when no requirements section' do
      result = described_class.extract_requirements(content: '# No Requirements Here')
      expect(result).to eq([])
    end
  end
end
