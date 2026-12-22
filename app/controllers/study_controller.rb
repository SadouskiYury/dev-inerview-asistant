class StudyController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: %i[preview confirm]
  before_action :catalog, only: %i[index save]
  before_action :load_card, only: %i[card practice live record play erase]
  rescue_from ArgumentError, ActionController::ParameterMissing do
    render plain: t("messages.invalid"), status: 422
  end

  def index
    @plan = StudyStore.get("plan") || { "goal" => "Senior Ruby Backend", "target" => 80, "items" => [], "days" => [] }
    @plan["goal"] = t("messages.goal") if @plan["goal"].blank? || @plan["goal"] == "Senior Ruby Backend"
    @answers = StudyStore.list("answer/").index_by { |row| row["id"] }
    @report = StudyReport.new(@entries)
    @required = @plan["items"].reject { |item| item["optional"] }.pluck("id")
    @scope = StudyReport.new(@entries.select { |e| @required.include?(e.id) }, @report.history)
    @done = @answers.keys + @report.latest.keys
    outstanding = @plan["items"].pluck("id") - @done
    @next = (@required & outstanding).first || outstanding.first
    @resume = @report.pending.keys.last
    @scheduled = @plan["days"].empty? || @plan["days"].include?(Date.current.cwday.to_s)
  end

  def save
    items = @titles.keys.filter_map do |id|
      rank = params.dig(:order, id)
      next if rank.blank?
      { id:, rank: Integer(rank).clamp(1, 999), optional: params.dig(:optional, id) == "1" }
    end
    date = params[:date].presence
    Date.iso8601(date) if date
    StudyStore.put("plan", { goal: (params[:goal] == t("messages.goal") ? nil : params[:goal].to_s.first(120)), date:, days: Array(params[:days]) & ("1".."7").to_a,
                             target: params[:target].to_i.clamp(1, 100), items: items.sort_by { |i| i[:rank] } })
    redirect_to study_path, notice: t("messages.plan")
  end

  def attempt
    entry = LessonCatalog.all.find { |e| e.id == params[:slug] }
    return head :not_found unless entry
    attempt = Attempt.record!(entry, params[:version], params[:token], params[:rows])
    render json: attempt.data["results"]
  end

  def behavioral
    @questions = PracticeCatalog.cards.select { |id, _| id.start_with?("b-") }
    @originals = StudyStore.get("personal") || {}
    @notes = StudyStore.list("answer/").index_by { |a| a["id"] }
  end

  def card
    session[:turn] = 0 if live?
    @answer = StudyStore.get("answer/#{@id}") || {}
    @stories = StudyStore.list("answer/").select { |a| a["story"].present? && a["id"] != @id }
    @personal = StudyStore.get("personal")&.dig(@id)
    @audio = StudyStore.get("audio/#{@id}") if recording?
  end

  def practice
    marks = Array(params[:marks]) & @card[:marks].each_index.map(&:to_s)
    row = params.permit(:answer, :story, :prompt, :verdict).to_h.transform_values { |v| v.to_s.first(12000) }
    raise ArgumentError if row["answer"].blank?
    StudyStore.put("answer/#{@id}", row.merge(id: @id, marks:, date: Date.current))
    redirect_to card_path(@id), notice: t("messages.answer")
  end

  def preview
    if request.get?
      draft = StudyStore.get("draft")
      return redirect_to study_path unless draft
      @token, @preview = draft.values_at("token", "answers")
      return
    end

    @preview = PersonalDocument.parse(params[:document])
    @token = SecureRandom.uuid
    StudyStore.put("draft", { token: @token, answers: @preview })
  end

  def confirm
    draft = StudyStore.get("draft")
    raise ArgumentError unless draft && draft["token"] == params[:token]
    StudyStore.put("personal", draft["answers"]) if params[:save] == "yes"
    StudyStore.delete("draft")
    redirect_to study_path
  end

  def live
    return head :forbidden unless live? && params[:consent] == true
    reply = params[:reply].to_s
    raise ArgumentError unless reply.length.between?(1, 2000)
    turn = session.fetch(:turn, 0)
    return head :too_many_requests if turn >= 2
    session[:turn] = turn + 1
    render json: { question: Interviewer.ask(@card[:title], reply, turn) }
  end

  def record
    return head :forbidden unless recording?
    file = params.require(:recording)
    raise ArgumentError unless file.size.between?(1, 6.megabytes) && file.content_type == "audio/webm"
    StudyStore.put("audio/#{@id}", { bytes: Base64.strict_encode64(file.read), transcript: params[:transcript].to_s.first(6000) })
    head :created
  end

  def play
    return head :forbidden unless recording?
    audio = StudyStore.get("audio/#{@id}")
    return head :not_found unless audio
    send_data Base64.strict_decode64(audio["bytes"]), type: "audio/webm", disposition: "inline"
  end

  def erase
    StudyStore.delete("audio/#{@id}")
    redirect_to card_path(@id), status: :see_other
  end

  private

  def load_card
    @id = params[:id]
    @card = PracticeCatalog.cards[@id]
    head :not_found unless @card
  end

  def catalog
    @entries = LessonCatalog.all
    @cards = PracticeCatalog.cards
    @titles = @entries.to_h { |e| [e.id, e.title] }.merge(@cards.transform_values { |c| c[:title] })
  end

  def live? = ENV["BEHAVIORAL_LIVE"] == "1" && @id.match?(/\Ab-2[0-3]\z/)
  def recording? = ENV["BEHAVIORAL_RECORDING"] == "1" && @id.start_with?("b-")
  helper_method :live?, :recording?
end
