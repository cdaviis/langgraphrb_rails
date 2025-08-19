# frozen_string_literal: true

class Attachment < ApplicationRecord
  validates :kind, presence: true
  validates :file, presence: true
end
