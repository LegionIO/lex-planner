# frozen_string_literal: true

RSpec.describe Legion::Extensions::Planner::Helpers::ContextGatherer do
  let(:repo_info) { { owner: 'LegionIO', name: 'lex-exec', default_branch: 'main', language: 'ruby' } }
  let(:config) { { load_repo_docs: true, load_file_tree: true, max_context_files: 50 } }

  describe '.gather' do
    it 'returns a context hash' do
      result = described_class.gather(repo: repo_info, config: config, work_item_id: 'test-uuid')
      expect(result).to be_a(Hash)
    end

    it 'includes a file_tree key' do
      result = described_class.gather(repo: repo_info, config: config, work_item_id: 'test-uuid')
      expect(result).to have_key(:file_tree)
    end

    it 'includes a docs key' do
      result = described_class.gather(repo: repo_info, config: config, work_item_id: 'test-uuid')
      expect(result).to have_key(:docs)
    end

    it 'includes a relevant_files key' do
      result = described_class.gather(repo: repo_info, config: config, work_item_id: 'test-uuid')
      expect(result).to have_key(:relevant_files)
    end
  end

  describe '.store_context!' do
    it 'stores context in Legion::Cache' do
      context = { file_tree: ['lib/foo.rb'], docs: {}, relevant_files: [] }
      described_class.store_context!(work_item_id: 'uuid-1', context: context)
      expect(Legion::Cache.get('fleet:context:uuid-1')).not_to be_nil
    end

    it 'returns the cache key' do
      context = { file_tree: [], docs: {}, relevant_files: [] }
      key = described_class.store_context!(work_item_id: 'uuid-2', context: context)
      expect(key).to eq('fleet:context:uuid-2')
    end
  end

  describe '.load_context' do
    it 'returns nil when no context cached' do
      expect(described_class.load_context(context_ref: 'fleet:context:missing')).to be_nil
    end

    it 'returns cached context when available' do
      context = { file_tree: ['lib/bar.rb'], docs: {}, relevant_files: [] }
      described_class.store_context!(work_item_id: 'uuid-3', context: context)
      loaded = described_class.load_context(context_ref: 'fleet:context:uuid-3')
      expect(loaded[:file_tree]).to eq(['lib/bar.rb'])
    end
  end

  describe '.doc_file_names' do
    it 'includes standard documentation files' do
      names = described_class.doc_file_names
      expect(names).to include('CLAUDE.md', 'README.md', 'AGENTS.md')
    end
  end
end
