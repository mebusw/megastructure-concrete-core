---
name: megastructure-concrete-core
description: Use when the user wants to generate or package 1:2 vertical megastructure images/videos in 巨构, 巨物, 砼核, concrete-core, brutalist, colossal architecture style. Trigger for requests like 巨构, 砼核风格, 巨型建筑, 遮天蔽日建筑, 主题巨构视频, 按母提示词生成, fixed 20s beat edit, or using the Benn running up on hill BGM timeline.
---

# Megastructure Concrete Core

用这个 Skill 生成“主题驱动的巨构巨物砼核风格”图片，并把 5 张图合成固定 20 秒视频。除非用户另有要求，默认中文沟通。

## Output Location

所有图片、contact sheet、视频、检查文件和中间产物都必须放在用户当前对话的工作区，也就是当前任务的 workspace/cwd 下。不要把任何产物写进 Skill 目录；Skill 目录只存放说明、脚本和内置 BGM。

推荐目录结构：

```bash
<current-workspace>/
  generated/<theme_slug>/
    images/
    contact_sheet.png
    beat_edit/
```

调用脚本前先在当前工作区执行，或显式传入 `WORKSPACE_DIR="<current-workspace>"`。图片目录 `IMAGE_DIR` 也应位于当前工作区内。

## Image Workflow

当用户只给主题时，不追问构图或风格，直接套用母提示词。默认生成 5 张，`1:2` 竖版；测试用 `1k`，正式成片用 `4k`。图片生成优先使用 `$XHX-Media-Gen`，模型 `gpt-image-2`，`quality auto`。

图片必须保存到当前工作区的主题目录，例如 `<current-workspace>/generated/<theme_slug>/images/`。正式图片文件名建议为 `<theme_slug>_megastructure_01.png` 到 `<theme_slug>_megastructure_05.png`。

母提示词模板，将 `{主题}` 替换为用户主题，并按主题改写环境、色彩、光照和材质：

```json
{主题}，一座遮天蔽日的太空级/文明级巨构建筑砸落、矗立或嵌入在主题环境中，砼核风格与巨型粗野主义建筑语言，monolithic brutalist concrete megastructure, colossal concrete core, immense structural mass, vast load-bearing structure, gigantic cantilevered volume, exposed mega-joints, monumental scale.

建筑必须是一个完整统一的巨型建筑体，有清晰的主形态和整体轮廓逻辑，不是碎片、零件、残骸或乱七八糟部件拼凑。建筑形态根据 {主题} 自由创作，可以有直线、斜面、弧度、曲面、拱形、环形、流线或非直角结构，但必须保持整体性、稳定性和建筑可信度。

竖版 1:2 构图，超低机位远距离仰视，建筑大到突破镜头并占据画面 70% 以上，画面太小无法容纳完整建筑，只能展示建筑的一部分结构；不是故意裁切特写，而是因为建筑巨大到无法完整展示。参照人物、车辆、机械、营地或地形必须非常小，放在画面下方远处，只用于衬托尺度，不抢视觉焦点。

整体质感为 clean illustration, smooth shading, soft lighting, controlled details, minimal texture, high clarity, refined edges, smooth gradients, refined but not oversharpened. 结构精致但不过度锐化，轮廓清楚，大块面清晰，避免过密线条。色彩与光照完全服务 {主题}，使用舒适的低饱和中性色调；画面干净，不压抑，不过脏，不混入与主题无关的色彩倾向。
```

正向风格固定包含：

```
clean illustration, smooth shading, soft lighting, controlled details, minimal texture, high clarity, refined edges, smooth gradients, refined but not oversharpened, large quiet forms, broad unbroken surfaces, unified architectural mass, coherent silhouette, theme-specific palette, comfortable low saturation neutral tones, clear atmospheric depth, monumental scale
```

负向约束固定包含：

```
no noise, no grain, no artifacts, no high frequency detail, no dirty texture, no oversharpen, no blotchy surfaces, no chaotic details, no dense linework, no repeated parallel ribs, no twin contour lines, no double outlines, no ghosting, no motion blur, no unrelated color cast, no cluttered foreground, no scale reference competing with the building, no scattered parts, no kitbash collage, no random mechanical fragments, no broken-apart building, no pile of unrelated components
```

主题适配规则：

- “砼核风格”只规定建筑语言和构图，不固定色调。
- 每个主题单独确定环境、色彩、光照、材质和尺度参照物。
- 冰雪主题用冷白、冰蓝、蓝灰、银色漫射光；海边主题用潮湿空气、海雾、低饱和蓝灰与岩岸色；草地主题用低饱和绿色；夜晚主题用明亮月光、冷色高反差和清晰边缘。
- 5 张图的建筑形态必须根据主题自由创作并明显区分，不使用固定形状搭配。
- 每张图都必须是一座整体建筑，不允许把建筑拆散成零件、碎块或随机结构拼贴。
- 允许使用弧度、曲面、拱形、环形和非直角结构；不要求全部是直角、方块或硬边。
- 建筑必须大到突破镜头，画面只能容纳建筑的一部分结构。

生成后必须用 PIL 检查 4K 图片能正常读取，并制作 contact sheet 给用户确认整体方向、色彩、清晰度和巨物感。

## Video Workflow

固定视频规格：

- 画幅：`1920 x 3840`
- 帧率：`24fps`
- 总时长：`20s`
- BGM：Skill 内置 `assets/audio/Benn - running up on hill full.mp3`
- 音频前裁：`1.3s`
- 音频渐隐：最后 `3s`，从 `17s` 开始到 `20s` 结束
- 切换方式：硬切，不加转场

固定时间轴，时间码按 `mm:ss:ff`、`24fps` 解释：

| 切换点 | 秒数 | 说明 |
| --- | ---: | --- |
| `00:00:00` | `0.000` | 第 1 张 |
| `00:02:24` | `3.000` | 第 2 张 |
| `00:05:06` | `5.250` | 第 3 张 |
| `00:08:06` | `8.250` | 第 4 张 |
| `00:10:23` | `10.958333` | 第 5 张 |
| `00:13:09` | `13.375` | 第 1 张 |
| `00:15:21` | `15.875` | 第 2 张 |
| `00:20:00` | `20.000` | 结束 |

合成脚本位于：

```bash
/Users/ronglecat/.codex/skills/megastructure-concrete-core/scripts/build_theme_megastructure_20s_video.sh
```

最简调用：把 5 张主题图放在同一目录，文件名排序即为播放顺序：

```bash
cd "<current-workspace>"
IMAGE_DIR="<current-workspace>/generated/<theme_slug>/images" \
bash "./scripts/build_theme_megastructure_20s_video.sh" \
  "<current-workspace>/generated/<theme_slug>/beat_edit/<theme_slug>_20s_benn_trim_1p3s_fadeout_3s.mp4"
```

自动取图会忽略 `contact_sheet`、`preview`、`grid`、`thumb` 等检查用图片。正式图片文件名建议带 `01` 到 `05`，避免排序歧义。

精确指定 5 张图：

```bash
cd "<current-workspace>"
IMAGE_DIR="<current-workspace>/generated/<theme_slug>/images" \
IMG1="theme_megastructure_01.png" \
IMG2="theme_megastructure_02.png" \
IMG3="theme_megastructure_03.png" \
IMG4="theme_megastructure_04.png" \
IMG5="theme_megastructure_05.png" \
bash "./scripts/build_theme_megastructure_20s_video.sh" \
  "<current-workspace>/generated/<theme_slug>/beat_edit/<theme_slug>_20s_benn_trim_1p3s_fadeout_3s.mp4"
```

合成后必须用 `ffprobe` 验证：时长 `20.000000`，视频 `1920 x 3840`，`24fps`，H.264；音频 AAC，`20.000000`。
