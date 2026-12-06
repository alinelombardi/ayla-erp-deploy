# Ayla ERP — deploy unificado

Repositório só de empacotamento: não tem código próprio, referencia (via git
submodule) os dois repositórios reais do ERP e builda os dois juntos numa
imagem Docker só, que serve o front e a API pelo mesmo endereço.

- `backend/` → submódulo de [financeiro-back](https://github.com/alinelombardi/financeiro-back) (branch `v2-saas`)
- `frontend/` → submódulo de [financeiro_front](https://github.com/alinelombardi/financeiro_front) (branch `v2-saas`)

## Recuperar as versões fixadas neste pacote

```sh
git submodule update --init --recursive
```

Este comando recupera os commits exatos de frontend e backend registrados no
pacote. Não publica o ERP nem altera o banco de dados.

## Atualizar explicitamente os submódulos antes de buildar

A atualização abaixo acompanha a branch `v2-saas`. Revise as novas referências
e registre o commit do pacote antes de usá-lo em uma publicação.

```sh
git submodule update --remote
```

## Build local

```sh
docker build -t ayla-erp .
docker run --rm -p 3000:3000 \
  -e DATABASE_URL="postgresql://usuario:senha@host:5432/banco" \
  -e JWT_SECRET="..." \
  -e CRON_SECRET="..." \
  -e ALLOWED_ORIGIN="https://erp.aylapapelaria.com.br" \
  ayla-erp
```

Com `VITE_API_URL` vazio (padrão), o front chama a API na mesma origem —
funciona porque os dois estão juntos no mesmo container/porta. Se um dia
front e back forem hospedados separados, buildar com:

```sh
docker build -t ayla-erp --build-arg VITE_API_URL=https://erp-api.seudominio.com.br .
```

## Variáveis de ambiente necessárias em produção

Ver `backend/.env.example` pra lista completa (banco, JWT, Mercado Pago,
e-mail, Telegram, certificado fiscal, `CRON_SECRET` etc.).
