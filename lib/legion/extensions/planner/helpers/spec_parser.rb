# frozen_string_literal: true

module Legion
  module Extensions
    module Planner
      module Helpers
        module SpecParser
          extend self

          def parse(content:)
            return { title: nil, sections: {} } if content.nil? || content.strip.empty?

            lines = content.lines.map(&:rstrip)
            title = extract_title(lines)
            sections = extract_sections(lines)

            { title: title, sections: sections }
          end

          def extract_requirements(content:)
            parsed = parse(content: content)
            section = parsed[:sections]['Requirements']
            return [] if section.nil?

            section.lines
                   .map(&:strip)
                   .select { |line| line.start_with?('- ') }
                   .map { |line| line.sub(/\A-\s*/, '') }
          end

          private

          def extract_title(lines)
            title_line = lines.find { |l| l.match?(/\A#\s+/) }
            return nil unless title_line

            title_line.sub(/\A#\s+/, '').strip
          end

          def extract_sections(lines)
            sections = {}
            current_section = nil
            current_content = []

            lines.each do |line|
              if line.match?(/\A##\s+/)
                sections[current_section] = current_content.join("\n").strip if current_section
                current_section = line.sub(/\A##\s+/, '').strip
                current_content = []
              elsif current_section
                current_content << line
              end
            end

            sections[current_section] = current_content.join("\n").strip if current_section

            sections
          end
        end
      end
    end
  end
end
