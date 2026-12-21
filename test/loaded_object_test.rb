# frozen_string_literal: true

require "test_helper"

module Psych
  module Pure
    class LoadedObjectTest < Minitest::Test
      def test_nil_predicate_with_comments
        ["", "---", "---\n", "--- null\n", "--- ~\n"].each do |yaml|
          result = Psych::Pure.load(yaml, comments: true)
          assert_predicate result, :nil?, yaml.inspect
        end

        ["--- false\n", "--- ''\n", "--- \"null\"\n"].each do |yaml|
          refute_predicate Psych::Pure.load(yaml, comments: true), :nil?, yaml.inspect
        end
      end

      def test_wrapped_nil_preserves_its_source_when_dumped
        yaml = "--- null # keep\n"
        result = Psych::Pure.load(yaml, comments: true)

        assert_predicate result, :nil?
        refute_predicate result, :dirty
        assert_equal yaml, Psych::Pure.dump(result)
      end

      def test_mutation
        result = Psych::Pure.load("foo: bar", comments: true)

        result["foo"].upcase!
        assert_predicate result["foo"], :dirty
        assert_equal "BAR", result["foo"]

        dumped = Psych::Pure.dump(result)
        assert_equal "---\nfoo: BAR\n", dumped
      end

      def test_query
        result = Psych::Pure.load("foo: bar", comments: true)

        result["foo"].length
        refute_predicate result["foo"], :dirty
      end
    end
  end
end
