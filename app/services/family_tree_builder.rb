# app/services/family_tree_builder.rb
class FamilyTreeBuilder
  def initialize(family)
    @user_ids = family.family_memberships.pluck(:user_id).uniq
  end

  def root_for(user)
    return nil unless @user_ids.include?(user.id)
    current, seen = user, Set.new
    while (parent = current.parents.find { |p| @user_ids.include?(p.id) })
      break if seen.include?(current.id)
      seen << current.id
      current = parent
    end
    current
  end

  def build(user, visited = Set.new)
    return nil if user.nil? || visited.include?(user.id)
    visited << user.id

    partners = partners_of(user).reject { |p| visited.include?(p.id) }
    partners.each { |p| visited << p.id }

    children = children_of(user, partners)
                 .reject { |c| visited.include?(c.id) }
                 .filter_map { |c| build(c, visited) }

    { user: user, profile: user.user_profile, partners: partners, children: children }
  end

  private

  def partners_of(user)
    ids = UserPartner.where("user_id = ? OR partner_id = ?", user.id, user.id)
                     .pluck(:user_id, :partner_id).flatten.uniq - [ user.id ]
    User.includes(:user_profile).where(id: ids & @user_ids)
  end

  def children_of(user, partners)
    parent_ids = [ user.id ] + partners.map(&:id)
    User.includes(:user_profile).joins(:parent_relationships)
        .where(user_parent_child_relationships: { parent_id: parent_ids })
        .where(id: @user_ids).distinct
  end
end
