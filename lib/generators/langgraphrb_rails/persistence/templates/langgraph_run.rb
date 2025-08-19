# frozen_string_literal: true

class LanggraphRun < ApplicationRecord
  # Status enum
  enum status: {
    queued: 0,
    running: 1,
    succeeded: 2,
    failed: 3,
    canceled: 4
  }
  
  # Validations
  validates :thread_id, presence: true
  validates :graph, presence: true
  validates :status, presence: true
  
  # Scopes
  scope :active, -> { where(status: [:queued, :running]) }
  scope :completed, -> { where(status: [:succeeded, :failed, :canceled]) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Callbacks
  before_create :set_default_status
  
  # Methods
  def running!
    update(status: :running)
  end
  
  def succeeded!(final_state = nil)
    update(status: :succeeded, state: final_state || state)
  end
  
  def failed!(error_message = nil)
    update(status: :failed, error: error_message)
  end
  
  def canceled!
    update(status: :canceled)
  end
  
  def active?
    queued? || running?
  end
  
  def completed?
    succeeded? || failed? || canceled?
  end
  
  private
  
  def set_default_status
    self.status ||= :queued
  end
end
