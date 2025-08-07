class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new
    if user.role == 'admin'
      can :manage, :all
    elsif user.role == 'buyer'
      can :read, Product
      can :read, Category
      can :create, Cart
      can :manage, Cart, user_id: user.id
    end
  end
end