class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new # Guest user
    if user.admin?
      can :manage, :all
    else
      can :read, Product
      can :read, Category
      can :manage, Cart, user_id: user.id
      can :manage, Order, user_id: user.id
    end
  end
end