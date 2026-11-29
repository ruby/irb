# frozen_string_literal: false
require 'tempfile'
require 'irb'
require 'irb/source_finder'
require 'irb/workspace'

require_relative "helper"

module TestIRB
  class SourceFinderTest < TestCase
    def test_colorized_content_strips_cr_from_crlf_file
      IRB.conf[:USE_COLORIZE] = false
      Tempfile.create(['crlf_example', '.rb']) do |f|
        f.print("class CRLFExample\r\n  def greet\r\n    'hello'\r\n  end\r\nend\r\n")
        f.close

        load f.path

        workspace = IRB::WorkSpace.new(binding)
        context = Struct.new(:workspace).new(workspace)
        source = IRB::SourceFinder.new(context).find_source('CRLFExample#greet')

        assert_equal("  def greet\n    'hello'\n  end\n", source.colorized_content)
      end
    ensure
      IRB.conf.delete(:USE_COLORIZE)
      Object.send(:remove_const, :CRLFExample) if defined?(::CRLFExample)
    end
  end
end
