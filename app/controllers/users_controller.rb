class UsersController < ApplicationController
  PER_PAGE = 10

  before_action :require_admin!
  before_action :load_user, only: %i[update]

  def index
    @breadcrumb = :users
    @page = [ params[:page].to_i, 1 ].max
    load_users
  end

  def update
    if @user.update(user_params)
      flash.now[:notice] = t("flash.users.updated")
    else
      flash.now[:alert] = @user.errors.full_messages.to_sentence
    end

    @page = [ params[:page].to_i, 1 ].max
    load_users

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to users_path(page: @page) }
    end
  end

  private
    def load_user
      @user = User.find(params[:id])
    end

    def load_users
      scope = filtered_users
      @total_count = scope.count
      @users = scope.with_attached_avatar.order(:name).limit(PER_PAGE).offset((@page - 1) * PER_PAGE)
    end

    def filtered_users
      User.search(params[:search]).filter_by_role(params[:role]).filter_by_active(params[:active])
    end

    def user_params
      params.expect(user: [ :name, :email_address, :phone, :role, :active ])
    end
end
