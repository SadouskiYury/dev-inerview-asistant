import "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import QuizController from "quiz_controller"
import SnapshotController from "snapshot_controller"

import CourseProgressController from "course_progress_controller"

const application = Application.start()
application.register("quiz", QuizController)
application.register("snapshot", SnapshotController)

application.register("course-progress", CourseProgressController)

import InterviewController from "interview_controller"
application.register("interview", InterviewController)

document.addEventListener("change", event => {
  if (event.target.id === "locale-picker") event.target.form.requestSubmit()
})
