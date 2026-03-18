# Docker Swarm com Vagrant

Este projeto configura um pequeno cluster Docker Swarm usando Vagrant + VirtualBox com duas VMs:

- `master` — nó manager Docker Swarm
- `node01` — nó worker Docker Swarm

## Estrutura do projeto

- `Vagrantfile` — define máquinas, recursos, IPs e provisionamento via shell scripts
- `docker-script.sh` — instala Docker nas VMs
- `manager.sh` — inicializa `docker swarm init` no manager, cria volume `app_html`, popula a página inicial e cria serviço Apache com mount de volume
- `worker.sh` — script gerado pelo manager com o comando de join do worker

## Requisitos

Antes de executar:

- VirtualBox instalado
- Vagrant instalado
- Conexão com internet (para instalar Docker via script)

## Como usar

1. No diretório do projeto, execute:

```bash
vagrant up
```

2. O Vagrant cria as VMs definidas no `Vagrantfile`, instala Docker e configura Swarm.

3. Se tudo correr bem, o manager inicializa o Swarm e gera `worker.sh` com o token de join.

4. Verifique no manager:

```bash
vagrant ssh master
sudo docker node ls
```

Você deverá ver o `master` e o worker (`node01`) como nós do Swarm.

5. Teste a aplicação Apache de fora da VM (no host):

```bash
curl http://192.168.10.2
```

Você deve ver o HTML da página criada no volume `app_html`.

## Como funciona

### Provisionamento

- O `Vagrantfile` cria as máquinas `master` e `node01` com rede `public_network` e IPs fixos:
  - `192.168.10.2` — master
  - `192.168.10.3` — worker

- Para cada VM, o Vagrant executa `docker-script.sh` para instalar Docker.

- No `master`, também executa `manager.sh` para:
  1. `docker swarm init --advertise-addr "192.168.10.2:2377"`
  2. Captura o token de join worker e escreve `/vagrant/worker.sh`
  3. Cria volume `app_html`, popula página inicial e cria serviço Apache2 (`httpd`) com mount de volume via `docker service create --name apache2 --publish published=80,target=80 --replicas=2 --mount type=volume,src=app_html,dst=/usr/local/apache2/htdocs httpd:latest`

- No `node01`, executa `worker.sh` (gerado pelo manager) para entrar no cluster.

## Comandos úteis

- Parar VMs:

```bash
vagrant halt
```

- Reiniciar:

```bash
vagrant reload --provision
```

- Destruir o ambiente:

```bash
vagrant destroy -f
```

- Acessar manager:

```bash
vagrant ssh master
```

- Acessar worker:

```bash
vagrant ssh node01
```

- Listar nós Swarm (no manager):

```bash
sudo docker node ls
```

## Observações

- O `worker.sh` armazenado em `/vagrant` depende do token gerado dinamicamente pelo manager. Se refizer o cluster do zero, execute `vagrant reload --provision` ou `vagrant up --provision` para atualizar o token.

- Este projeto é um ambiente de prova de conceito rápido. Em produção, recomenda-se:
  - Usar rede privada isolada
  - Configurar volumes, gerenciamento de chaves e certificados
  - Usar múltiplos managers e workers redundantes

---

## Contato

Este projeto foi criado para aprender Docker Swarm e Vagrant com provisionamento básico de shell durante o curso Docker Fundamentals da DIO.
