-- Banco de demonstração do IA Triagem de Chamados.
-- O PostgreSQL roda este arquivo só na primeira vez que o volume do banco é criado
-- (montado pelo docker-compose.yml em /docker-entrypoint-initdb.d).
-- Os chamados abaixo são fictícios, apenas para testar a API.

CREATE TABLE IF NOT EXISTS chamados (
    id                  SERIAL PRIMARY KEY,
    descricao           TEXT        NOT NULL,
    setor               TEXT,
    tipo                TEXT,
    local               TEXT,
    equipamento         TEXT,
    data_abertura       TIMESTAMP   NOT NULL DEFAULT NOW(),
    categoria_sugerida  TEXT,
    prioridade_sugerida TEXT
);

INSERT INTO chamados (descricao, setor, tipo, local, equipamento) VALUES
    ('Projetor da sala 204 não liga e a aula começa em 20 minutos.',
     'Audiovisual', 'Incidente', 'Sala 204', 'Projetor'),
    ('Professor não consegue acessar o e-mail institucional desde ontem.',
     'Suporte', 'Incidente', 'Sala dos professores', 'Notebook'),
    ('Solicito instalação do Stata no laboratório 3 para a aula de quinta-feira.',
     'Laboratórios', 'Requisição', 'Laboratório 3', 'Computadores do laboratório'),
    ('Microfone sem fio do auditório com chiado durante as apresentações.',
     'Audiovisual', 'Incidente', 'Auditório', 'Microfone sem fio'),
    ('Impressora do 2º andar imprimindo páginas em branco.',
     'Suporte', 'Incidente', '2º andar', 'Impressora');
