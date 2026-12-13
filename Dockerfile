# Imagem da API IA Triagem de Chamados
# Build:  docker build -t nat-ia-triagem .
# Rodar:  docker run --env-file .env -p 8000:8000 nat-ia-triagem

FROM python:3.12-slim

# Sem arquivos .pyc e com log direto no console do container
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Dependências primeiro: assim o Docker reaproveita esta camada em cache
# quando só o código muda.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Código da aplicação (o .dockerignore deixa de fora .env, testes e arquivos locais)
COPY . .

# Roda como usuário sem privilégios de administrador
RUN useradd --create-home --uid 1000 appuser
USER appuser

EXPOSE 8000

# Verifica a cada 30 s se a API responde na rota de status
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/')" || exit 1

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
