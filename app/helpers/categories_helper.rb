module CategoriesHelper
  def all_categories
    @all_categories ||= Category.all.sort_by { |a| a.display_name.downcase }
  end

  def categories_for_select
    all_categories.map { |cat| [cat.display_name, cat.id] }
  end

  def category_icon(category)
    icon_name = category.icon_name
    glyph(icon_name) if icon_name
  end
end
