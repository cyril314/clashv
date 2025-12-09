#!/bin/bash
installFun() {
  LIB_GTK=$(yum list installed | grep libappindicator-gtk3 2>&1)
  if [ "$LIB_GTK" == "" ]; then
    yum -y install libappindicator-gtk3-12.10.0-13.el7.x86_64
    if [ "$?" != "0" ]; then
      echo "Please change the software to download the source!!"
      exit $?
    fi
  fi
  PY_VERSION=$(python -V 2>&1 | awk '{print $2}' | awk -F '.' '{print $1}')
  echo "The system default python version: $PY_VERSION"
  E_PIP=$(hash pip 2>&1 | grep 'not found')
  if [ "$?" == "0" ]; then
    echo "Python begin installation 'pip' command"
    python ./get-pip$PY_VERSION.py
    if [ "$?" != "0" ]; then
      exit $?
    fi
  else
    echo "Python can use 'pip' command"
  fi
  RUAMEL=$(pip show ruamel.yaml 2>&1 | grep 'WARNING' | awk '{print $1}')
  if [ "$RUAMEL" == "WARNING:" ]; then
    echo "Python begin installation 'ruamel.yaml' plug-ins"
    pip install ruamel.yaml
    if [ "$?" != "0" ]; then
      exit $?
    fi
  fi

  mkdir -p ~/.config/clash
  mkdir -p /opt/ClashV/zenipy

  cp ./clash /opt/ClashV
  cp ./config.yaml ~/.config/clash
  cp ./Country.mmdb ~/.config/clash
  python -m py_compile ./zenipy/*.py
  mv ./zenipy/*.pyc /opt/ClashV/zenipy
  cp ./clashv.png /opt/ClashV/logo.png
  cp ./logo-w.svg /opt/ClashV/logo-w.svg
  cp ./logo-b.svg /opt/ClashV/logo-b.svg
  cp ./ClashV.desktop /usr/share/applications/ClashV.desktop

  chmod +x /opt/ClashV/clash

  echo "success"
}

unInstallFun() {
  ps -ef | grep clash | grep '/ClashV' | grep -v grep | awk '{print $2}' | xargs kill -9 >/dev/null 2>&1 &

  rm -r ~/.config/clash/

  sudo rm -r /opt/ClashV/
  sudo rm /usr/share/applications/ClashV.desktop

  ps -ef | grep defunct | grep -v grep | awk '{print $3}' | xargs kill -9 >/dev/null 2>&1 &

  echo "success"
}

installDockerFun() {
  yum -y install gcc gcc-c++ && yum install -y yum-utils device-mapper-persistent-data lvm2
  IS_REPO=$(yum-config-manager --enable | grep docker)
  if [ "$IS_REPO" == "" ]; then
    yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
    yum makecache fast
  fi
  LIB_DOC=$(yum list installed | grep 'docker' 2>&1)
  if [ "$LIB_DOC" == "" ]; then
    echo "Begin installation 'docker' command"
    yum -y install docker-ce
    systemctl start docker
    systemctl enable docker
  fi
  DOC_COM=$(docker-compose version 2>&1 | grep 'not found')
  if [ "$DOC_COM" != "" ]; then
    echo "Begin installation 'docker-compose' command"
    curl -L "https://github.com/docker/compose/releases/download/1.29.2/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
  fi
}

case "$1" in
ins)
  installFun
  ;;
unins)
  unInstallFun
  ;;
indoc)
  installDockerFun
  ;;
*)
  echo "ins|unins|indoc"
  ;;
esac
