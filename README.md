> 이 게임은 AI(Codex)의 도움으로 제작했습니다. 게임 로직, 도트 그래픽, 음악과 효과음을 만드는 데 AI를 활용했습니다.
>
> This game was made with the assistance of AI (Codex). AI helped create the game logic, pixel art, music, and sound effects.

# Parrying and Running

검은 연기에 쫓기는 공주가 적의 공격을 받아치며 최대한 멀리 달리는 2D 도트 횡스크롤 게임입니다. 캐릭터는 자동으로 달리고, 패링에 성공하면 속도가 올라 검은 연기와의 거리가 벌어집니다. 달린 거리에 따라 낮과 밤이 바뀌고 숲, 성벽, 바위산이 이어집니다.

## 실행 및 조작

Windows 64비트 배포용 ZIP을 모두 풀고 `Parrying and Running.exe`를 실행합니다. 소스 프로젝트는 Godot 4.7.2에서 열고 **F5**로 실행할 수 있습니다.

| 키 | 동작 |
| --- | --- |
| Enter | 시작 및 재도전 |
| Space | 패링 |
| ↑ | 점프 |
| ↓ | 슬라이딩 |

## 플레이 방법

- **금빛 신호**가 터지면 **Space를 한 번** 누릅니다. 적 머리 위 베기 자국은 남은 공격 횟수입니다. 연격은 빛이 터질 때마다 따로 패링합니다. 너무 일찍 누르거나 같은 타격에 연타하면 실패합니다.
- **검붉은 신호**가 뜨면 **↑**로 점프해 피합니다.
- **1,000m마다 보스전**이 열립니다. 보스의 투사체를 세 번 반사해 쓰러뜨리고, 지진은 점프로 피합니다. 보스전에서 세 번 실패하면 연기에 잡힙니다.
- 검은 연기에 닿으면 게임이 끝나며 최고 거리가 저장됩니다.

## 에셋 및 배포 고지

게임 아이콘, 캐릭터와 배경 그림, 이펙트, 배경음악, 효과음은 이 프로젝트에서 직접 만들거나 코드로 합성합니다. 배경음악의 멜로디와 반주는 코드에 정의되어 있으며 외부 음원이나 녹음 샘플을 사용하지 않습니다. UI는 Godot에 포함된 기본 글꼴을 사용합니다.

게임을 배포할 때 실행 파일과 함께 [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt)를 포함합니다. 이 파일에는 Godot 4.7.2의 엔진 라이선스와 번들 구성 요소 고지가 들어 있습니다. 다른 버전이나 맞춤 내보내기 템플릿을 사용한다면 해당 빌드의 고지로 갱신합니다. [Godot 공식 배포 라이선스 안내](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)

## English

Parrying and Running is a 2D pixel-art side-scrolling runner. A princess flees a cloud of black smoke, parrying attacks to run as far as she can. She runs automatically, and successful parries boost her speed and put distance between her and the smoke. As you travel through forests, castle walls, and rocky mountains, the sky cycles between day and night.

### Running the game and controls

Extract the Windows 64-bit ZIP and run `Parrying and Running.exe`. To run the source project, open it in Godot 4.7.2 and press **F5**.

| Key | Action |
| --- | --- |
| Enter | Start or retry |
| Space | Parry |
| ↑ | Jump |
| ↓ | Slide |

### How to play

- When the **gold flash** appears, press **Space once**. The slash marks above an enemy show how many attacks remain. For a combo, parry each attack on its own flash. Pressing too early or pressing repeatedly during the same attack causes the parry to fail.
- When the **dark red flash** appears, press **↑** to jump over the attack.
- A **boss fight** begins every **1,000 meters**. Reflect three projectiles to defeat the boss and jump to avoid its earthquakes. Three mistakes during a boss fight let the smoke catch you.
- The run ends when the smoke reaches you. Your best distance is saved.

### Assets and distribution notices

The game icon, pixel art, visual effects, music, and sound effects were made for this project or synthesized in code. The music uses a melody and accompaniment defined in code, with no external audio or recorded samples. The interface uses Godot’s built-in font.

When distributing the game, include [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt) alongside the executable. It contains the Godot 4.7.2 license and notices for bundled components. If you use another version or a custom export template, update the notices to match that build. [Godot’s official licensing guide](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)

