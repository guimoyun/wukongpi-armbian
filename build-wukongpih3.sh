#!/usr/bin/env bash
set -Eeuo pipefail

if (($# > 1)); then
	printf '用法：%s [bookworm|trixie]\n' "${BASH_SOURCE[0]}" >&2
	exit 2
fi

RELEASE="${1:-bookworm}"
case "${RELEASE}" in
	bookworm | trixie) ;;
	*)
		printf '不支持的 Debian 版本：%s（可选 bookworm 或 trixie）\n' "${RELEASE}" >&2
		exit 2
		;;
esac

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ARMBIAN_BUILD_DIR="${ROOT_DIR}/.build/armbian-build"
ARMBIAN_BUILD_URL="https://github.com/armbian/build.git"
ARMBIAN_BUILD_COMMIT="91816c9884c363748a648c9d5695afb26e9f7c49"
ARMBIAN_BUILD_ARCHIVE="${ROOT_DIR}/vendor/armbian-build-91816c9.tar.xz"
ARMBIAN_BUILD_CHECKSUM="${ARMBIAN_BUILD_ARCHIVE}.sha256"

BUILD_LOG="${ROOT_DIR}/output/wukongpih3-${RELEASE}-build.log"
mkdir -p "${ROOT_DIR}/.build" "${ROOT_DIR}/output"

if [[ -d "${ARMBIAN_BUILD_DIR}/.git" && "$(git -C "${ARMBIAN_BUILD_DIR}" config --get wukongpi.upstream-commit || true)" == "${ARMBIAN_BUILD_COMMIT}" ]]; then
	git -C "${ARMBIAN_BUILD_DIR}" reset --hard HEAD
elif [[ -d "${ARMBIAN_BUILD_DIR}/.git" ]] && git -C "${ARMBIAN_BUILD_DIR}" cat-file -e "${ARMBIAN_BUILD_COMMIT}^{commit}" 2>/dev/null; then
	git -C "${ARMBIAN_BUILD_DIR}" checkout --force --detach "${ARMBIAN_BUILD_COMMIT}"
elif [[ ! -e "${ARMBIAN_BUILD_DIR}" ]]; then
	if ! (cd "${ROOT_DIR}" && sha256sum --check --status "${ARMBIAN_BUILD_CHECKSUM}"); then
		printf 'Armbian 源码包校验失败：%s\n' "${ARMBIAN_BUILD_ARCHIVE}" >&2
		exit 1
	fi
	ARMBIAN_STAGE_DIR="${ROOT_DIR}/.build/armbian-build-stage-$$"
	mkdir -p "${ARMBIAN_STAGE_DIR}"
	tar -xJf "${ARMBIAN_BUILD_ARCHIVE}" -C "${ARMBIAN_STAGE_DIR}"
	git -C "${ARMBIAN_STAGE_DIR}" init --quiet
	git -C "${ARMBIAN_STAGE_DIR}" config user.name "WukongPi build snapshot"
	git -C "${ARMBIAN_STAGE_DIR}" config user.email "wukongpi-build@localhost"
	git -C "${ARMBIAN_STAGE_DIR}" config wukongpi.upstream-commit "${ARMBIAN_BUILD_COMMIT}"
	git -C "${ARMBIAN_STAGE_DIR}" add --force --all
	git -C "${ARMBIAN_STAGE_DIR}" commit --quiet -m "Armbian source snapshot ${ARMBIAN_BUILD_COMMIT}"
	git -C "${ARMBIAN_STAGE_DIR}" remote add origin "${ARMBIAN_BUILD_URL}"
	mv "${ARMBIAN_STAGE_DIR}" "${ARMBIAN_BUILD_DIR}"
else
	printf '构建目录不是已识别的固定版本。请备份后移走：%s\n' "${ARMBIAN_BUILD_DIR}" >&2
	exit 1
fi

# Keep only one selectable board in the vendored framework.
find "${ARMBIAN_BUILD_DIR}/config/boards" -maxdepth 1 -type f -delete
git -C "${ARMBIAN_BUILD_DIR}" clean -fdx -- userpatches
mkdir -p "${ARMBIAN_BUILD_DIR}/userpatches"
cp -a "${ROOT_DIR}/userpatches/." "${ARMBIAN_BUILD_DIR}/userpatches/"

printf 'Armbian commit: %s\n' "${ARMBIAN_BUILD_COMMIT}"
printf 'Board: wukongpih3 (Allwinner H3, XR819)\n'
printf 'Debian release: %s\n' "${RELEASE}"

unset BOARD BRANCH
(
	cd "${ARMBIAN_BUILD_DIR}"
	EXPERT=yes \
	BUILD_REPOSITORY_URL="${ARMBIAN_BUILD_URL}" \
	BUILD_REPOSITORY_COMMIT="${ARMBIAN_BUILD_COMMIT}" \
	./compile.sh build \
		BOARD=wukongpih3 \
		BRANCH=current \
		BUILD_DESKTOP=no \
		BUILD_MINIMAL=yes \
		KERNEL_CONFIGURE=no \
		NO_QUESTIONS=yes \
		RELEASE="${RELEASE}" \
		KERNEL_GIT=shallow \
		INSTALL_ARMBIAN_FIRMWARE=no \
		KERNELBRANCH=commit:18432203ad73e7a43af5a25973d8c8f0746a8121 \
		KERNELSOURCE=https://github.com/armbian/linux.git
) 2>&1 | tee "${BUILD_LOG}"

mapfile -t images < <(find "${ARMBIAN_BUILD_DIR}/output/images" -maxdepth 1 -type f -name "*Wukongpih3*_${RELEASE}_current_*.img" -printf '%T@ %p\n' | sort -nr | cut -d' ' -f2-)
if ((${#images[@]} == 0)); then
	printf '没有生成悟空派 H3 镜像。请检查构建日志。\n' >&2
	exit 1
fi

sha256sum "${images[0]}" | tee -a "${BUILD_LOG}"
printf '镜像：%s\n' "${images[0]}"
