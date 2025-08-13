class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  has_many :carts, dependent: :destroy
  validates :role, inclusion: { in: %w[admin buyer] }

  def admin?
    role == 'admin'
  end
end



