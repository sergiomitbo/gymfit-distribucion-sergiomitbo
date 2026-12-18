#!/bin/bash
# Script que ejecuta checkinstall para crear el .deb de GymFit Manager.
# Copia el JAR y las librerías a /opt y crea el comando gymfit-manager.
mkdir -p /opt/gymfit-manager
cp gymfit-manager.jar /opt/gymfit-manager/
cp -r lib /opt/gymfit-manager/

cat > /usr/local/bin/gymfit-manager <<'FIN'
#!/bin/bash
java -jar /opt/gymfit-manager/gymfit-manager.jar
FIN
chmod +x /usr/local/bin/gymfit-manager
