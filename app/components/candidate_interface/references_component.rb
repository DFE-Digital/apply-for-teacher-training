module CandidateInterface
  class ReferencesComponent < ApplicationComponent
    include ViewHelper

    attr_reader :references, :reference_condition

    delegate :met?, to: :reference_condition, allow_nil: true, prefix: true

    def initialize(references:, reference_condition:)
      @references = references
      @reference_condition = reference_condition
    end
  end
end
