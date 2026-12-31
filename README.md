# dmrun для Сьерры

Тестовая сборка клиента [dmrun](https://github.com/sernseek/dmrun) для захода на сервера SierraBay вместо Dream Seeker. Сборка неофициальная: правки под Сьерру есть только здесь.

## Что нужно

- Windows 10 или 11, 64 бита.
- [BYOND 516](https://www.byond.com/download/), в котором ты вошёл в свой аккаунт и хотя бы раз зашёл на сервер.
- [Visual C++ x64](https://aka.ms/vs/17/release/vc_redist.x64.exe). Обычно уже стоит.
- WebView2. В Windows 11 есть сразу, для Windows 10 его можно взять [у Microsoft](https://developer.microsoft.com/microsoft-edge/webview2/).

## Как запустить

1. Скачай [dmrun-sierra.zip](https://github.com/userbaza/dmrun-sierra/releases/latest/download/dmrun-sierra.zip) из раздела Releases. В самом репозитории программ нет, только скрипт и правки.
2. Открой свойства архива, поставь «Разблокировать» и распакуй его. Программы не подписаны, без этого Windows будет предупреждать при запуске.
3. Запусти `connect.cmd`.

На несколько секунд откроется и сам закроется Dream Seeker: так клиент получает вход в BYOND. Потом появится окно игры. Закроешь его, и всё остановится.

Другой адрес, например резервный или свой локальный сервер:

```
connect.cmd byond://game.celadon.pro:1350
connect.cmd 127.0.0.1:1350
```

Если порт 8384 занят, добавь `-Port 8390`.

## Как устроен вход

`connect.ps1` запускает мост `dmrun.exe` и клиент `dmrun-client.exe`. Мост открывает твой настоящий Dream Seeker на локальный адрес, передаёт его вход на сервер и закрывает его.

- Пароль и его хеш ни скрипт, ни мост не видят.
- Мост читает `cfg\cauth.txt` в папке данных BYOND (обычно `Документы\BYOND`), где BYOND хранит ключи входа на сервера. Никому не отправляй этот файл.
- Мост слушает только `127.0.0.1`, снаружи к нему не подключиться.
- Имя вверху справа (`Spaceman`) просто подпись клиента. Сервер видит твой аккаунт BYOND.

## Что проверено

Вход, лобби, осмотр предметов, настройка персонажа, меню по правой кнопке, речь над головой, стрельба очередью с зажатой кнопкой, прицел-кольцо из Combat Extended, экранчики статуса на стенах, вид сектора на консоли, обводка предметов под курсором, горячие клавиши в лобби, долгий бой, редактор кода телекоммуникаций. Проверялось на одном компьютере: Windows 11, NVIDIA RTX 2050. На других видеокартах может быть иначе, это и хочется узнать.

## Если что-то сломалось

Пришли папку `logs`, снимок экрана и пару слов, что ты делал. Номер версии виден при запуске и лежит в `logs\version.txt`. Следующий запуск перезапишет журналы, поэтому скопируй их сразу. В журналах есть твой ключ BYOND и адрес сервера, паролей там нет.

## Исходники

[source/dmrun.patch](https://github.com/userbaza/dmrun-sierra/blob/main/source/dmrun.patch) содержит все правки к коммиту `b2d000d95b5648362dd6dd44bbed623490bfc647` из [sernseek/dmrun](https://github.com/sernseek/dmrun). Собрать самому, находясь в папке dmrun:

```
git checkout b2d000d95b5648362dd6dd44bbed623490bfc647
git apply dmrun.patch
cargo build --locked --profile fast-release --features jit -p dmrun
cd native-client
cargo build --locked --profile fast-release --bin dmrun-client --bin dmrun-webview-host
```

Три готовых `.exe` положи в папку `bin` рядом с `connect.cmd`.

## Авторы

- dmrun: [sernseek](https://github.com/sernseek/dmrun) и участники проекта, лицензия MIT (`LICENSE`).
- Правки для Сьерры и скрипт входа: Userbaza.
