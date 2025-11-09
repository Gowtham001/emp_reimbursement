class Bill < ApplicationRecord
  # Associations #
  belongs_to :user

  # Enums #
  enum :status, { pending: 0, approved: 1, rejected: 2 }
  enum :category, { food: 0, travel: 1, other: 2 }

  # Validations #
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :category, presence: true, inclusion: { in: categories.keys }
  validates :status, presence: true, inclusion: { in: statuses.keys }
  validates :user_id, presence: true
end
