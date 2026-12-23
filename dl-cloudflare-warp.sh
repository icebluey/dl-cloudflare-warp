#!/bin/bash
export PATH=$PATH:/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin
TZ='UTC'; export TZ
umask 022
_tmp_dir="$(mktemp -d)"
cd "${_tmp_dir}"

_dl_warp_ub() {
  cloudflare_warp_ver="$(wget -qO- "https://pkg.cloudflareclient.com/dists/${_distro}/main/binary-amd64/Packages" | grep -i 'Package: cloudflare-warp' -A 1000 | grep -i '^Version' | head -n 1 | sed -n -e '/Version/s|[^0-9]*\([0-9.]\)|\1|p')"
  cloudflare_warp_filepath="$(wget -qO- "https://pkg.cloudflareclient.com/dists/${_distro}/main/binary-amd64/Packages" | grep -i 'Package: cloudflare-warp' -A 1000 | grep -i '^Filename' | head -n 1 | awk '{print $2}')"
  cloudflare_mesh_filepath="$(wget -qO- "https://pkg.cloudflareclient.com/dists/${_distro}/main/binary-amd64/Packages" | grep -i 'Package: cloudflare-mesh' -A 1000 | grep -i '^Filename' | head -n 1 | awk '{print $2}')"
  printf "Downloading Cloudflare warp \033[32m${_dir} ${cloudflare_warp_ver}\033[0m:\n"
  mkdir -p "${_dir}" && cd "${_dir}"
  wget -c -t 9 -T 9 "https://pkg.cloudflareclient.com/${cloudflare_warp_filepath}"
  wget -c -t 9 -T 9 "https://pkg.cloudflareclient.com/${cloudflare_mesh_filepath}"
  sleep 1
  find ./ -maxdepth 1 -type f -name 'cloudflare*amd64.deb' | while read -r file; do
    mv -v -- "$file" "${file%.deb}_${_dist_tag}.deb"
  done
  cd ..
  echo "Completed"
}

_dl_warp_el() {
  cloudflare_warp_ver="$(wget -qO- "https://pkg.cloudflareclient.com/dists/resolute/main/binary-amd64/Packages" | grep -i 'Package: cloudflare-warp' -A 1000 | grep -i '^Version' | head -n 1 | sed -n -e '/Version/s|[^0-9]*\([0-9.]\)|\1|p')"
  printf "Downloading Cloudflare warp \033[32mel ${cloudflare_warp_ver}\033[0m:\n"
  mkdir -p el && cd el
  wget -c -t 9 -T 9 "https://pkg.cloudflareclient.com/rpm/9/x86_64/cloudflare-warp-${cloudflare_warp_ver}-1.el9.x86_64.rpm"
  wget -c -t 9 -T 9 "https://pkg.cloudflareclient.com/rpm/9/x86_64/cloudflare-mesh-${cloudflare_warp_ver}-1.el9.x86_64.rpm"
  wget -c -t 9 -T 9 "https://pkg.cloudflareclient.com/rpm/10/x86_64/cloudflare-warp-${cloudflare_warp_ver}-1.el10.x86_64.rpm"
  wget -c -t 9 -T 9 "https://pkg.cloudflareclient.com/rpm/10/x86_64/cloudflare-mesh-${cloudflare_warp_ver}-1.el10.x86_64.rpm"
  cd ..
  echo "Completed"
}

_distro="jammy"
_dir="22.04"
_dist_tag=ub2204
_dl_warp_ub

_distro="noble"
_dir="24.04"
_dist_tag=ub2404
_dl_warp_ub

_distro="resolute"
_dir="26.04"
_dist_tag=ub2604
_dl_warp_ub

_dl_warp_el

rm -fr /tmp/_out
mkdir /tmp/_out

find ./ -type f -iname '*cloudflare*.deb' -o -iname '*cloudflare*.rpm' | xargs -I '{}' /bin/cp -v '{}' /tmp/_out/
sleep 1
cd /tmp/_out
sha256sum -b *.deb *.rpm > sha256sums.txt
find ./ -type f -iname '*cloudflare*.deb' -o -iname '*cloudflare*.rpm' | sed 's|^\./||g' | xargs -I '{}' bash -c "sha256sum -b '{}' > '{}'.sha256"
/bin/ls -1 cloudflare-warp*_amd64_ub2604.deb | sed -e 's|.*cloudflare-warp_||g' -e 's|_amd.*||g' > .version.txt
echo
echo '  done'
echo
exit
