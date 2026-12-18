class ConfigController < ApplicationController
  # GET /config
  def show
    render_entity(Container.get_config(user_id: current_user.id).call)
  end

  # PATCH /config/saveAll  { delimiter:, compare_prompt: }
  def save_all
    cfg = Container.update_config(user_id: current_user.id).call(**config_params)
    render_entity(cfg)
  end

  private

  def config_params
    params.permit(:delimiter, :compare_prompt).to_h.symbolize_keys
  end
end
