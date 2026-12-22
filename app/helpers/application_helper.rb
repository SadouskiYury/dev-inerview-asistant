module ApplicationHelper
  def navigation_section
    return :course if controller_name == "lessons"
    return unless controller_name == "study"
    return :behavioral if action_name == "behavioral" || @id&.start_with?("b-")
    return :review if @id&.start_with?("r-")

    :plan
  end
end
