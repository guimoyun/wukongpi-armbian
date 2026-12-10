#!/usr/bin/env bash
set -Eeuo pipefail

if (($# != 0)); then
	printf '此脚本不接受参数；它只构建悟空派 H3 Zero。\n' >&2
	exit 2
fi

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ARMBIAN_BUILD_DIR="${ROOT_DIR}/.build/armbian-build"
ARMBIAN_BUILD_URL="https://github.com/armbian/build.git"
ARMBIAN_BUILD_COMMIT="91816c9884c363748a648c9d5695afb26e9f7c49"

mkdir -p "${ROOT_DIR}/.build" "${ROOT_DIR}/output"

if [[ ! -d "${ARMBIAN_BUILD_DIR}/.git" ]]; then
	git clone --filter=blob:none --no-checkout "${ARMBIAN_BUILD_URL}" "${ARMBIAN_BUILD_DIR}"
fi

remote_url="$(git -C "${ARMBIAN_BUILD_DIR}" remote get-url origin)"
if [[ "${remote_url%/}" != "${ARMBIAN_BUILD_URL%.git}" && "${remote_url%/}" != "${ARMBIAN_BUILD_URL%/}" ]]; then
	printf '构建目录的 origin 不是官方 Armbian 仓库：%s\n' "${remote_url}" >&2
	exit 1
fi

git -C "${ARMBIAN_BUILD_DIR}" fetch --depth=1 origin "${ARMBIAN_BUILD_COMMIT}"
git -C "${ARMBIAN_BUILD_DIR}" checkout --force --detach "${ARMBIAN_BUILD_COMMIT}"
# Keep only one selectable board in the downloaded framework.
find "${ARMBIAN_BUILD_DIR}/config/boards" -maxdepth 1 -type f -delete
cp -a "${ROOT_DIR}/userpatches/." "${ARMBIAN_BUILD_DIR}/userpatches/"

printf 'Armbian commit: %s\n' "${ARMBIAN_BUILD_COMMIT}"
printf 'Board: wukongpih3 (Allwinner H3, XR819)\n'

unset BOARD BRANCH
(
	cd "${ARMBIAN_BUILD_DIR}"
	EXPERT=yes ./compile.sh build \
		BOARD=wukongpih3 \
		BRANCH=current \
		BUILD_DESKTOP=no \
		BUILD_MINIMAL=yes \
		KERNEL_CONFIGURE=no \
		NO_QUESTIONS=yes \
		RELEASE=bookworm \
		KERNEL_GIT=shallow \
		INSTALL_ARMBIAN_FIRMWARE=no \
		KERNELBRANCH=commit:18432203ad73e7a43af5a25973d8c8f0746a8121 \
		KERNELSOURCE=https://github.com/armbian/linux.git
) 2>&1 | tee "${ROOT_DIR}/output/wukongpih3-build.log"

mapfile -t images < <(find "${ARMBIAN_BUILD_DIR}/output/images" -maxdepth 1 -type f -name '*Wukongpih3*.img' -printf '%T@ %p\n' | sort -nr | cut -d' ' -f2-)
if ((${#images[@]} == 0)); then
	printf '没有生成悟空派 H3 镜像。请检查构建日志。\n' >&2
	exit 1
fi

sha256sum "${images[0]}" | tee -a "${ROOT_DIR}/output/wukongpih3-build.log"
printf '镜像：%s\n' "${images[0]}"
