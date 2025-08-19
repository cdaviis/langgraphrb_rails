# frozen_string_literal: true

class <%= class_name %> < ApplicationRecord
  # Add validations, associations, and methods as needed
<% if attributes.map(&:name).include?('thread_id') -%>
  validates :thread_id, presence: true, uniqueness: true
<% end -%>
<% if attributes.map(&:name).include?('state') -%>
  # Ensure state is always a hash
  def state
    super || {}
  end
<% end -%>
end
