class Hotel < ApplicationRecord
  belongs_to :user
  has_many :rooms, dependent: :destroy

  validates :name, :location, :stars, presence: true
  validates :stars, inclusion: { in: 1..5 }

  before_destroy :prevent_deletion_with_bookings, prepend: true

  private

  def prevent_deletion_with_bookings
    return unless rooms.joins(:bookings).exists?

    errors.add(:base, "A property with reservation history cannot be deleted")
    throw :abort
  end
end
