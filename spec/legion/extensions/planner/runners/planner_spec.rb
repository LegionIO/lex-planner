# frozen_string_literal: true

RSpec.describe Legion::Extensions::Planner::Runners::Planner do
  let(:runner) { Module.new { extend Legion::Extensions::Planner::Runners::Planner } }

  let(:work_item) do
    {
      work_item_id: 'uuid-plan-001',
      source:       'github',
      source_ref:   'LegionIO/lex-exec#42',
      title:        'Fix sandbox timeout on macOS',
      description:  'The exec sandbox times out after 30s on macOS ARM64',
      repo:         { owner: 'LegionIO', name: 'lex-exec', default_branch: 'main', language: 'ruby' },
      config:       {
        priority:             :medium,
        complexity:           :moderate_feature,
        estimated_difficulty: 0.5,
        planning:             { enabled: true, solvers: 1, validators: 1, max_iterations: 2 },
        implementation:       { solvers: 1, validators: 3, max_iterations: 5, models: nil },
        validation:           { enabled: true, run_tests: true, run_lint: true, security_scan: true, adversarial_review: true },
        feedback:             { drain_enabled: true, max_drain_rounds: 3, summarize_after: 2 },
        context:              { load_repo_docs: true, load_file_tree: true, max_context_files: 50 }
      },
      pipeline:     {
        stage:            'assessed',
        trace:            [{ stage: 'assessor', node: 'test', started_at: '2026-04-12T00:00:00Z', completed_at: '2026-04-12T00:00:01Z' }],
        attempt:          0,
        feedback_history: [],
        plan:             nil,
        changes:          nil,
        review_result:    nil,
        pr_number:        nil,
        branch_name:      nil,
        context_ref:      nil
      }
    }
  end

  describe '#plan' do
    it 'returns success' do
      result = runner.plan(work_item: work_item)
      expect(result[:success]).to be true
    end

    it 'sets pipeline.plan with approach' do
      result = runner.plan(work_item: work_item)
      expect(result[:work_item][:pipeline][:plan]).to have_key(:approach)
    end

    it 'sets pipeline.plan with files_to_modify' do
      result = runner.plan(work_item: work_item)
      expect(result[:work_item][:pipeline][:plan][:files_to_modify]).to be_an(Array)
      expect(result[:work_item][:pipeline][:plan][:files_to_modify]).not_to be_empty
    end

    it 'sets pipeline stage to planned' do
      result = runner.plan(work_item: work_item)
      expect(result[:work_item][:pipeline][:stage]).to eq('planned')
    end

    it 'sets pipeline.context_ref' do
      result = runner.plan(work_item: work_item)
      expect(result[:work_item][:pipeline][:context_ref]).to match(/\Afleet:context:/)
    end

    it 'adds a trace entry for planner' do
      result = runner.plan(work_item: work_item)
      trace = result[:work_item][:pipeline][:trace]
      expect(trace.last[:stage]).to eq('planner')
    end

    it 'preserves existing trace entries' do
      result = runner.plan(work_item: work_item)
      trace = result[:work_item][:pipeline][:trace]
      expect(trace.size).to eq(2)
      expect(trace.first[:stage]).to eq('assessor')
    end
  end

  describe '#gather_context' do
    it 'returns context with file_tree' do
      result = runner.gather_context(work_item: work_item)
      expect(result[:success]).to be true
      expect(result[:context]).to have_key(:file_tree)
    end

    it 'returns context with docs' do
      result = runner.gather_context(work_item: work_item)
      expect(result[:context]).to have_key(:docs)
    end

    it 'returns a context_ref' do
      result = runner.gather_context(work_item: work_item)
      expect(result[:context_ref]).to match(/\Afleet:context:/)
    end
  end
end
