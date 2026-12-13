# Deploy na AWS (EC2 + Docker Compose)

Guia para colocar a API do IA Triagem de Chamados no ar numa máquina virtual da AWS,
usando apenas o **Free plan** (créditos gratuitos para contas novas).

Ao final você terá:

- uma instância **EC2** com Linux (Amazon Linux 2023);
- a API e um **PostgreSQL** rodando em containers com **Docker Compose**;
- um banco de demonstração com 5 chamados fictícios;
- acesso à documentação interativa da API em `http://SEU-IP:8000/docs`.

Tempo estimado: 30 minutos.

---

## Antes de começar

1. O código com Docker precisa estar na branch `main` do GitHub (pull request aceito).
2. **Custo:** use sempre o **Free plan**. Se a AWS oferecer "Upgrade to Paid plan", recuse.
   Se a AWS pedir cartão, pare e avalie antes de continuar.
3. Desligue a máquina quando não estiver usando (passo 7): ela consome créditos enquanto está ligada.

---

## 1. Criar a conta

1. Acesse aws.amazon.com e clique em **Create an AWS account**. Dá para entrar com Google ou GitHub.
2. Na escolha de plano, selecione **Free plan**.

## 2. Criar um alerta de custo (2 minutos)

1. No console, pesquise **Budgets** e abra **Billing and Cost Management > Budgets**.
2. **Create budget** > **Use a template** > **Zero spend budget**.
3. Coloque seu e-mail e salve. Se qualquer centavo for cobrado, você recebe um aviso.

## 3. Escolher a região

No canto superior direito do console, escolha **US East (N. Virginia) us-east-1**.
É uma das regiões mais baratas, então os créditos duram mais.

## 4. Criar a máquina (EC2)

1. Pesquise **EC2** > **Launch instance**.
2. **Name:** `nat-ia-triagem`
3. **Application and OS Images:** **Amazon Linux 2023 AMI** (a opção padrão).
4. **Instance type:** escolha um tipo marcado como **Free tier eligible**. Se existir,
   prefira `t3.small` (2 GB de memória). `t3.micro` também funciona, mais devagar.
5. **Key pair:** clique em **Create new key pair**, nome `nat-ia-key`, tipo RSA, formato `.pem`.
   Guarde o arquivo baixado: é a "chave" de acesso por SSH.
6. **Network settings > Edit:**
   - Regra 1 (já vem): **SSH**, porta 22, Source type **My IP**.
   - **Add security group rule:** Type **Custom TCP**, Port range **8000**, Source type **My IP**.
     (Só o seu IP consegue acessar a API.)
7. **Configure storage:** pode deixar o padrão.
8. **Advanced details** (no final) > campo **User data**: cole o conteúdo inteiro do arquivo
   [`user-data.sh`](user-data.sh).
9. Clique em **Launch instance**.

## 5. Testar a API

1. Aguarde de 5 a 10 minutos: a máquina instala o Docker, baixa o projeto e sobe os containers.
2. Em **EC2 > Instances**, clique na instância e copie o **Public IPv4 address**.
3. No navegador, abra `http://SEU-IP:8000/` e veja a resposta:
   `{"status":"ok","servico":"IA Triagem de Chamados"}`
4. Abra `http://SEU-IP:8000/docs`, a documentação interativa (Swagger):
   - **POST /classificar/{chamado_id}** > **Try it out** > `chamado_id = 1` > **Execute**.
   - Sem chave da Anthropic, a resposta é **502** com a mensagem de erro do Claude. É o esperado:
     prova que a API está no ar e buscou o chamado no banco.
   - Com uma chave da Anthropic configurada (passo 6), a resposta traz o chamado e a classificação.

## 6. Ver por dentro (pelo navegador, sem instalar nada)

1. Em **EC2 > Instances**, selecione a instância > **Connect** > aba **EC2 Instance Connect** > **Connect**.
2. Comandos úteis:

```bash
sudo tail -n 30 /var/log/nat-ia-setup.log   # log da instalação automática
cd /opt/nat-ia-triagem
docker ps                                  # containers rodando
docker compose logs -f api                 # logs da API (Ctrl+C para sair)
docker compose exec db psql -U postgres -d chamados \
  -c "SELECT id, setor, descricao FROM chamados;"   # chamados no banco
```

3. Opcional, para a classificação por IA funcionar: `sudo nano .env`, preencha `ANTHROPIC_API_KEY=`,
   salve (Ctrl+O, Enter, Ctrl+X) e rode `docker compose up -d`. Atenção: o uso da API da Anthropic é cobrado à parte.

## 7. Desligar para não gastar créditos

- **Pausar:** **Instance state > Stop instance**. Para voltar, **Start instance**.
  O IP público muda a cada vez que a máquina liga.
- **Apagar de vez:** **Instance state > Terminate instance**.

---

## O que este deploy pratica

| Tema | Onde aparece |
|---|---|
| Nuvem AWS | EC2, Security Groups, Key Pairs, região, Budgets |
| Linux | Amazon Linux 2023, `dnf`, `systemctl`, swap, SSH |
| Containers | Docker, Docker Compose, rede entre containers, volumes |
| Banco de dados | PostgreSQL em container, script de carga inicial (`db/init.sql`) |
| Automação | Script de inicialização (`user-data.sh`) que monta o ambiente sozinho |
| Segurança | Portas liberadas só para o seu IP, `.env` com senha aleatória fora do Git |
