#!/bin/bash
set -e

# Inicializa o Swarm no manager e gera o script de join para workers
sudo docker swarm init --advertise-addr "192.168.10.2:2377"
sudo docker swarm join-token worker | grep docker > /vagrant/worker.sh

# Cria volume para a aplicação Apache2
sudo docker volume create app_html

# Popula o volume com uma página inicial simples
sudo docker run --rm -v app_html:/usr/local/apache2/htdocs busybox sh -c 'cat > /usr/local/apache2/htdocs/index.html <<"EOF"
<html>
<head><title>Bem-vindo ao Apache no Docker Swarm</title></head>
<body>
<h1>Apache2 rodando em Docker Swarm</h1>
<p>Seja bem-vindo ao site servido pelo serviço <strong>apache2</strong>.</p>
</body>
</html>
EOF'

# Cria serviço Apache2 (httpd) no Swarm com porta 80 exposta e mount de volume
sudo docker service create --name apache2 --publish published=80,target=80 --replicas 2 --mount type=volume,src=app_html,dst=/usr/local/apache2/htdocs httpd:latest

