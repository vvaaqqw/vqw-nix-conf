# NixOS 配置笔记

> 本文档由 `notes.txt` 整理而来，并补充了 WSL 配置的关键信息。

---

## 1. 通用硬件/电源管理

- `thinkfan` 是一个专门给联想 ThinkPad 系列用的风扇控制软件，不是一个通用软件。
- 如果不用 `thinkfan`，推荐使用 `thermald`；`rg thermald` 能看到相关注释。**不要什么都不用**。

## 2. Flatpak / 蓝牙 / stateVersion

- 要用 `flatseal` 调整 Nutstore（坚果云）和百度网盘的权限；目前禁用了 Wayland。
- 如果需要默认启用蓝牙，要把蓝牙设置那里的 `powerOnBoot` 改成 `true`。
- `rg stateVersion` 看下要改成什么；**home-manager 和 system 的 stateVersion 都要改**。

## 3. 休眠（Hibernation）

- 休眠需要配置好的 swap 设备。参考安装说明创建 swap 分区。
- `resumeDevice` 必须和 `swapon -s` 的输出匹配，尤其是在使用映射卷（LUKS、LVM、LUKS 下的 LVM 等）时。
- 如果使用 swapfile，还需要指定 offset。
- 参考：<https://wiki.nixos.org/wiki/Power_Management>
- 操作：`rg boot.resumeDevice` 并修改 `hardware-config` 的内容。

## 4. 网络代理（Nix Daemon 不走环境变量）

Nix Daemon 一般不吃环境变量，并且实测使用 `sudo` 加 `nix` 也不会调用 daemon。如果不开透明代理，需要额外配置让 nix 走代理：

```bash
sudo mkdir /run/systemd/system/nix-daemon.service.d/
cat << EOF >/run/systemd/system/nix-daemon.service.d/override.conf
[Service]
Environment="http_proxy=socks5h://localhost:7891"
Environment="https_proxy=socks5h://localhost:7891"
Environment="all_proxy=socks5h://localhost:7891"
EOF

sudo systemctl daemon-reload
sudo systemctl restart nix-daemon
```

> 端口和协议按实际情况改，例如 `7890`、`http` 等。

然后可以用：

```bash
proxychains4 -f /etc/nixos/misc/prx.conf nh os boot
```

---

## 5. NixOS-WSL 配置

### 5.1 新增的 flake target

```bash
sudo nixos-rebuild switch --flake /etc/nixos#wsl
```

也可以先 build 验证再 switch：

```bash
nix flake check
sudo nixos-rebuild build --flake /etc/nixos#wsl
sudo nixos-rebuild switch --flake /etc/nixos#wsl
```

### 5.2 关键设计

- **统一条件导入**：`modules/core/default.nix` 在 `host == "wsl"` 时自动排除以下真机/桌面模块：
  - `bootloader.nix`
  - `hardware.nix`
  - `tlp.nix`
  - `firejail.nix`
  - `commonsft.nix`（GUI 应用部分）
  - `xserver.nix`
  - `network.nix`
  - `pipewire.nix`
  - `services.nix`
  - `greetd-niri.nix`
  - `wayland.nix`
  - `steam.nix`
  - `virtualization.nix`
- **所有 host 共用的 CLI 工具**：
  - `commonsft-cli.nix`：包含 `nvfetcher`、`just`、`nurl`、`cachix`、`htop`、`unar`、`gocryptfs` 等
  - `commonapps-cli.nix`：包含 `openssl`、`aria2`、`ranger`
  - `packages-cli.nix`：包含 `ripgrep`、`eza`、`fd`、`lazygit`、`gcc`、`python3`、`alejandra` 等
  - WSL 也会导入这三个 CLI 模块。
- **WSL 专用脚本**：`scripts-wsl.nix` 提供 `nix-prx` 等 WSL 需要的脚本。
- **WSL 入口**：`hosts/wsl/default.nix` 只导入 `modules/core`，不导入 `hardware-configuration.nix`。
- **Home 配置**：WSL 使用 `modules/home/default.wsl.nix`，只包含 CLI / 终端 / 开发工具，不包含 Niri/Hyprland/Waybar/Swaylock/FCITX5 等桌面模块。

### 5.3 Justfile 中的 WSL 快捷命令

```bash
just wsl-build        # nixos-rebuild build .#wsl
just wsl-switch       # nixos-rebuild switch .#wsl
just wsl-boot         # nixos-rebuild boot .#wsl
just wsl-rollback     # nixos-rebuild switch --rollback
just validate-wsl     # nix flake check + build .#wsl + build .#ghostrace
just validate-ghostrace
just validate-leshy
just nvfetcher        # cd nvfpkgs && nix develop . -c nvfetcher
just update           # nvfetcher + nix flake update
```

> `nvfetcher` 和 `update` 使用 `nix develop . -c nvfetcher`，不需要 `nvfetcher` 预先安装在 PATH 中，WSL 第一次 switch 前也能用。如果尚未启用 flakes，先执行 Justfile 顶部注释里的 `nix develop --extra-experimental-features nix-command --extra-experimental-features flakes`。

### 5.4 网络

- WSL 有自己的网络栈，因此 WSL 配置**不启用 NetworkManager、firewall、nftables**。
- `networking.hostName` 设置为 `"wsl"`。
- 如果需要让 Windows 侧代理透传到 WSL，可以在 WSL 中配置 `http_proxy` / `https_proxy` 环境变量，或使用 `proxychains`。

### 5.4 测试与回滚

在修改配置后，先验证现有 host 未被破坏：

```bash
sudo nixos-rebuild build --flake /etc/nixos#ghostrace
```

再验证 WSL：

```bash
sudo nixos-rebuild build --flake /etc/nixos#wsl
sudo nixos-rebuild switch --flake /etc/nixos#wsl
```

如果 WSL 配置导致问题，回滚到上一个 generation：

```bash
sudo nixos-rebuild switch --rollback
```

### 5.5 注意事项

- 第一次 build `#wsl` 时会拉取 `nixos-wsl` input 并编译不少包，耗时较长。
- `modules/core/nh.nix` 中 `flake = "/etc/nixos"`；如果仓库 clone 到了别的路径，需要在 WSL 中覆盖或改用该路径。
- WSL 下 `users.users.spectre.extraGroups` 仍然保留 `networkmanager` / `video` / `audio` / `disk` 等分组；这些分组在 WSL 中没有实际服务对应，但无害。如后续精简可再调整。
