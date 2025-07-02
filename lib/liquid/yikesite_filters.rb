module Liquid
  module YikesiteFilters
    def menus(page_drop, start_level = 1, end_level = 15)
      puts "@@@@ YikesiteFilters menus" # rubocop:disable Rails/Output
      # Check for error in the data passed in
      raise "You are trying to access a menu level that doesn't exist => #{start_level} must be bigger than 1" if start_level < 1

      # What we are trying to do is create an array [page,[page.children,[page.children.children]],page,page]

      # We want start level and end level to be zero based.
      # We let the user enter it in one based though because its
      # easier for them to understand
      start_level -= 1
      end_level -= 1

      current_page = page_drop.source

      # If our current page has children, we want to see them on the menu so change our curent page to the first child
      page = current_page.children.empty? ? current_page : current_page.children.first

      # Find all the ansestors of the current page. We will use this to build the menu
      page_ancestors = page.ancestors

      # Create an array of the menus [current_sibling, current_sibling], [base_child, base_child, base_child], [base, base, base]
      menus = []
      menus << page.self_and_siblings.where(site: current_page.site)

      p = page
      until p.nil?
        menus << p.parent.self_and_siblings.where(site: current_page.site) if p.parent
        p = p.parent || nil
      end

      # Before we do this next part we should filter out the start and end level of what we want
      menus.reverse!
      menus = menus[start_level..end_level]
      menus.reverse!

      # Find its parent in the next array
      menus.each_with_index do |_menu_level, i|
        current = menus[i]
        parent = menus[i + 1]

        next if parent.nil? || index_of_ancestor(parent, page_ancestors).nil?
        index = index_of_ancestor(parent, page_ancestors) + 1
        # debugger
        parent.to_a.insert(index, current)
      end

      # Only take the last one, we have filled it up with all the arrays now
      menus = menus.last

      # raise "#{print_arrays("", menus)}"

      pages_to_list_recursive(menus.to_a, current_page)

      # rescue Exception => e
      #   return "YikeSite Page Template Error :: #{e}"
    end

    private

    def print_arrays(string, arr)
      arr.each do |a|
        string << if a.instance_of?(Array)
          "[#{print_arrays("", a)}],"
        else
          "#{a.name},"
        end
      end
      string.to_s
    end

    def index_of_ancestor(array, ancestors)
      ancestors.each do |page|
        return array.index(page) if array.include?(page)
      end
      nil
    end

    # TODO: Convert characters like & to &amp; to pass XHTML validators.
    def pages_to_list(pages)
      str = %(<ul class="level-1">)
      pages.each do |page|
        str += %(<li><a href="#{page.url}">#{page.name}</a></li>) if page.class != Array
      end
      str += %(</ul>)
    end

    # TODO: Convert characters like & to &amp; to pass XHTML validators.
    def pages_to_list_recursive(pages, current_page)
      return if pages.empty?

      str = %(<ul class="level-#{pages.first.level + 1}">)

      pages.each_index do |i|
        if pages[i].instance_of?(Webpage)
          next if pages[i].hidden?
          str += %(<li)
          str += %( class="active") if pages[i] == current_page || current_page.ancestors.include?(pages[i])
          str += %(><a href="#{pages[i].path}">#{pages[i].name}</a></li>)
        elsif pages[i].class != Page
          str += %(<li class="sub">)
          str += pages_to_list_recursive(pages[i], current_page)
          str += %(</li>)
        elsif !pages[i].is_hidden # Don't show any hidden pages
          str += %(<li)
          str += %( class="active") if pages[i] == current_page || current_page.ancestors.include?(pages[i])
          str += %(><a href="#{pages[i].url}">#{pages[i].name}</a></li>)
        end
      end

      str += %(</ul>)
    end
  end
end

Liquid::Template.register_filter(Liquid::YikesiteFilters)
