// 自定义客户端预设密码：构建时由 custom/patch.sh 写入，仓库里保持为空。
const PRESET_PASSWORD: &str = "";

pub fn apply() {
    if PRESET_PASSWORD.is_empty() {
        return;
    }
    if hbb_common::config::Config::has_permanent_password() {
        return;
    }
    if !hbb_common::config::Config::set_permanent_password(PRESET_PASSWORD) {
        hbb_common::log::error!("failed to apply preset permanent password");
    }
}
