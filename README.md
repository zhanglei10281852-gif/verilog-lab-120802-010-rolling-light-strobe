# 滚动曝光的光源预约和实际照明回执

检定架记录相机曝光申请、光源实际反馈和工作站取证请求。反馈由外置光电头独立提交。 采集记录为本地合成数据。回放时钟周期为 `clk` 20 ns。

曝光窗口按本地控制拍编号，`group` 指定该帧的行组，`window_revision` 是同一组窗口的更正代。`revoke` 选通时撤回对应组。`req` 提交请求，`dark=1` 为暗场，`group_mask` 指可代偿的行组集合。`photo` 为实际出光信号，`take` 为工作站接收许可。 `prefer_dark` 为新的竞争预约发生时的偏好选项。

## 记录格式

- `dark-and-light-contention`。共同窗口收窄时两类请求在途，光电反馈晚于下发且工作站暂停返回。
- `feedback-outlives-revision`。已有出光期间窗口被撤销，第二个请求随后使用同帧另一组。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset` | 1 |
| `window` | 1 |
| `frame` | 10 |
| `group` | 3 |
| `start_tick` | 12 |
| `stop_tick` | 12 |
| `window_revision` | 4 |
| `revoke` | 1 |
| `req` | 1 |
| `ticket` | 8 |
| `dark` | 1 |
| `group_mask` | 8 |
| `min_light` | 5 |
| `last_frame` | 10 |
| `photo` | 1 |
| `take` | 1 |
| `prefer_dark` | 1 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=dark-and-light-contention
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
