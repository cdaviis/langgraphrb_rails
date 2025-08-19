class GraphState < ApplicationRecord
  # Serialize the state as JSON
  serialize :state, JSON

  # Validations
  validates :thread_id, presence: true, uniqueness: true
  
  # Scopes
  scope :recent, -> { order(updated_at: :desc) }
  scope :expired, -> { where('updated_at < ?', 7.days.ago) }
  
  # Class methods for LangGraphRB integration
  class << self
    # Create a store adapter that uses this model for persistence
    def to_store
      LanggraphrbRails::Stores::ActiveRecordStore.new(model: self)
    end
  end
  
  # Get the last message in the conversation
  def last_message
    return nil unless state && state['messages'].present?
    state['messages'].last
  end
  
  # Get messages by role
  def messages_by_role(role)
    return [] unless state && state['messages'].present?
    state['messages'].select { |m| m['role'] == role.to_s }
  end
  
  # Get user messages
  def user_messages
    messages_by_role('user')
  end
  
  # Get assistant messages
  def assistant_messages
    messages_by_role('assistant')
  end
  
  # Get conversation summary
  def summary
    return "No messages" unless state && state['messages'].present?
    
    first_msg = state['messages'].first
    last_msg = state['messages'].last
    
    "#{state['messages'].size} messages, started with: \"#{first_msg['content'].truncate(30)}\""
  end
end
