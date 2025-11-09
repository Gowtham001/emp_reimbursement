class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :validatable

  # Associations #
  has_many :bills, dependent: :destroy

  # Enums #
  enum :role, { admin: 0, employee: 1 }
  enum :department, { hr: 0, engineering: 1, sales: 2, marketing: 3, finance: 4, operations: 5 }
  enum :designation, { intern: 0, junior: 1, senior: 2, team_lead: 3, manager: 4, director: 5 }

  # Validations #
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :department, presence: true
  validates :designation, presence: true
  validates :role, presence: true

  # Instance Methods #
  def fetch_accessible_bills
    admin? ? Bill.all : bills
  end

  def name
    "#{first_name} #{last_name}"
  end
end
