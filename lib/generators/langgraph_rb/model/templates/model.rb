class <%= class_name %> < ApplicationRecord
  # Serialize the state as JSON
  serialize :state, JSON

  # Validations
  validates :thread_id, presence: true, uniqueness: true
  
  # Class methods for LangGraphRB integration
  class << self
    # Create a store adapter that uses this model for persistence
    def to_store
      LanggraphrbRails::Stores::ActiveRecordStore.new(model: self)
    end
  end
end
