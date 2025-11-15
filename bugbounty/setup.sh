# Directory Structure Setup & Installation Script
#!/bin/bash

# === Create Directory Structure ===
mkdir -p bugbounty/{scripts,tools,output,}
cd ~/bugbounty
# === Create virtual environment ===
echo "[*] Setting up virtual environment."
python3 -m venv ~/bugbounty/tools/.venv
source ~/bugbounty/tools/.venv/bin/activate

# === Install Required Tools ===
echo "[*] Updating packages and installing dependencies..."
sudo apt update && sudo apt install -y \
amass \
golang \
ffuf \
wget \
jadx \
python3-pip \
dos2unix

go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
echo export PATH=$PATH:$HOME/go/bin >> $HOME/.bashrc
source $HOME/.bashrc

echo "[*] Downloading scripts."
wget -P ~/bugbounty https://raw.githubusercontent.com/raylbrwn1/Vulnscan/refs/heads/main/BugBounty/requirements
wget -P ~/bugbounty/scripts https://raw.githubusercontent.com/raylbrwn1/Vulnscan/refs/heads/main/BugBounty/bug-checker.sh
wget -P ~/bugbounty/scripts https://raw.githubusercontent.com/raylbrwn1/Vulnscan/refs/heads/main/BugBounty/set_sitescope.py
wget -P ~/bugbounty/scripts https://raw.githubusercontent.com/raylbrwn1/Vulnscan/refs/heads/main/BugBounty/site_recon.sh
git clone https://github.com/danielmiessler/SecLists.git ~/tools/SecLists


echo "[*] Making sure files are ready to use"
dos2unix requirements
dos2unix bug-checker.sh
dos2unix site_recon.sh

chmod +x ~/bugbounty/requirements
chmod +x ~/bugbounty/scripts/bug-checker.sh
chmod +x ~/bugbounty/scripts/set_sitescope.py
chmod +x ~/bugbounty/scripts/site_recon.sh

echo "[*] Cloning LinkFinder..."
git clone https://github.com/GerbenJavado/LinkFinder.git ~/bugbounty/tools/LinkFinder

echo "[*] Installing Python requirements..."
pip install -r ~/bugbounty/requirements

echo "[✓] Environment setup complete."

echo "Activating virtual environment '.venv'..."
source ~/bugbounty/tools/.venv/bin/activate
echo "'.venv' active!"
