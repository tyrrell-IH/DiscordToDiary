class DiaryEntriesController < ApplicationController
  def edit
    set_entry_and_user

    raise ActiveRecord::RecordNotFound unless current_user == @user
  end

  def update
    set_entry_and_user

    raise ActiveRecord::RecordNotFound unless current_user == @user

    ids = remove_attachment_ids

    DiaryEntry.transaction do
      @entry.update!(diary_entry_params)

      @entry.diary_attachments.where(id: ids).each do |attachment|
        attachment.destroy!
      end
    end

    redirect_to diary_path(@entry.diary),
                notice: "投稿を更新しました",
                status: :see_other

  rescue ActiveRecord::RecordInvalid
    render :edit, status: :unprocessable_entity
  end

  def destroy
    set_entry_and_user
    raise ActiveRecord::RecordNotFound unless current_user == @user

    diary = @entry.diary

    DiaryEntry.transaction do
      diary.lock!
      @entry.destroy!
      diary.destroy! unless diary.diary_entries.exists?
    end

    redirect_path =
      if diary.destroyed?
        user_diaries_path(@user, diary_month: diary.date.strftime("%Y-%m"))
      else
        diary_path(diary)
      end

    redirect_to redirect_path,
                notice: "投稿を削除しました",
                status: :see_other
  end

  private

  def diary_entry_params
    params.require(:diary_entry).permit(:content)
  end

  def remove_attachment_ids
    params.permit(remove_attachment_ids: [])
          .fetch(:remove_attachment_ids, [])
  end

  def set_entry_and_user
    @entry = DiaryEntry
               .includes(diary_attachments: { file_attachment: :blob })
               .find(params[:id])
    @user = @entry.diary.user
  end
end
