# corepair-server (systemd)

Systemd-шаблон для `corepair-server` (CoreIDE pairing server).

## Факты из кода

- Бинарь: `corepair-server` (`corepair-server/Cargo.toml`: `name = "corepair-server"`).
- Порт читается из env `COREPAIR_PORT` (`corepair-server/src/main.rs`: `read_port_from_env("COREPAIR_PORT", DEFAULT_PORT)`).
- Значение по умолчанию: `8787` (`DEFAULT_PORT: u16 = 8787`).
- Невалидное/пустое/`0` значение `COREPAIR_PORT` -> используется порт по умолчанию (warning в логах).
- Слушает `0.0.0.0:<port>` (`TcpListener::bind(SocketAddr::from(([0,0,0,0], config.port)))`).
- Доп. env из кода: `COREPAIR_CORS_ORIGINS` (CSV Origins для CORS; если не задан/пуст, разрешены any origin/method/header).

## Установка юнита

1. Скопируйте бинарь в PATH (пример):

   ```bash
   sudo install -Dm755 ./target/release/corepair-server /usr/local/bin/corepair-server
   ```

2. Отредактируйте `packaging/server/corepair-server.service` под свой хост:
   - `WorkingDirectory=` — путь к deploy/checkout (шаблон: `/opt/coreide`).
   - `ExecStart=` — абсолютный путь, если бинарь не в PATH.
   - При необходимости добавьте `User=`/`Group=` (в шаблоне намеренно не задано).
   - При необходимости поменяйте `Environment=COREPAIR_PORT=8787`.

3. Установите и активируйте юнит:

   ```bash
   sudo cp packaging/server/corepair-server.service /etc/systemd/system/corepair-server.service
   sudo systemctl daemon-reload
   sudo systemctl enable --now corepair-server
   ```

## Запуск / управление

```bash
sudo systemctl start corepair-server
sudo systemctl stop corepair-server
sudo systemctl restart corepair-server
sudo systemctl status corepair-server
```

Проверка порта (по умолчанию 8787):

```bash
ss -ltnp | grep 8787
curl -i http://127.0.0.1:8787/
```

## Логи

```bash
journalctl -u corepair-server -f
journalctl -u corepair-server -n 200 --no-pager
```

Сервис пишет логи в stdout/stderr (tracing subscriber с `EnvFilter`), поэтому они попадают в journald.