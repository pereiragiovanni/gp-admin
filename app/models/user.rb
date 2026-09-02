class User < ApplicationRecord
  has_secure_password

  has_many :sessions, dependent: :destroy

  has_one_attached :avatar

  enum :role, { member: 0, admin: 1 }, default: :member

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true

  scope :search, ->(term) { where("name ILIKE :term OR email_address ILIKE :term", term: "%#{term}%") if term.present? }
  scope :filter_by_role, ->(role) { where(role: role) if role.present? }
  scope :filter_by_active, ->(value) { where(active: value == "true") if value.present? }
end
