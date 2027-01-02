# cryptvoidlinux

To create a custom, up-to-date Void Linux bootable USB with pre-installed packages and your own automated installation script, use the official void-mklive tool.<br>
<p></p>
Because Void is a rolling release, void-mklive pulls the latest packages directly from the repositories at build time.<br>
<p></p>
It also lets you inject custom files and executable scripts straight into the live ISO's root filesystem.
<p></p>

#clone
git clone https://github.com/DeuxEx/cryptvoidlinux.git

#change authenicate way from https to ssh<br>
git remote set-url origin git@github.com:deuxex/cryptvoidlinux.git<br>

git add .<br>
git config --global user.email "mail"<br>
git config --global user.name "user"<br>
git commit -m "customized script"<br>
git push<br>
