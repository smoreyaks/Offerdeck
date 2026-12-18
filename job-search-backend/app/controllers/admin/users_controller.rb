module Admin
  class UsersController < BaseController
    # GET /admin/users
    def index
      render json: Container.list_users.call.map { |user| user_json(user) }
    end

    # PATCH /admin/users/:id/unlock  Lifts the lock after 10 failed sign-ins.
    def unlock
      render json: user_json(Container.unlock_user.call(id: params[:id]))
    end

    private

    def user_json(user)
      user.to_h.merge(locked: user.locked?)
    end
  end
end
