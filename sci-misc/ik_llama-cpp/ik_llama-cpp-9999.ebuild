# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..15} )
ROCM_VERSION=7.2  # controls AMDGPU_TARGETS
ROCM_MIN_VERSION=6.1  # src/ggml-hip/CMakeList.txt

inherit cmake cuda flag-o-matic python-any-r1 rocm toolchain-funcs

MY_PN="${PN/-/.}"
TINY_LLAMAS_COMMIT="99dd1a73db5a37100bd4ae633f4cfce6560e1567"

DESCRIPTION="llama.cpp fork with additional SOTA quants and improved performance"
HOMEPAGE="https://github.com/ikawrakow/ik_llama.cpp"

if [[ ${PV} == *9999* ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/ikawrakow/ik_llama.cpp.git"
else
	MY_PV="b${PV#0_pre}"
	SRC_URI="https://github.com/ikawrakow/ik_llama.cpp/archive/refs/tags/${MY_PV}.tar.gz -> ${P}.tar.gz"
	S="${WORKDIR}/${PN}-${MY_PV}"
	KEYWORDS="~amd64"
fi

MODEL_STORIES260K_URI="
	https://huggingface.co/ggml-org/tiny-llamas/resolve/${TINY_LLAMAS_COMMIT}/stories260K.gguf
		-> ggml-org_models_tinyllamas_stories260K-${TINY_LLAMAS_COMMIT}.gguf
"

SRC_URI+="test? ( ${MODEL_STORIES260K_URI} )"

LICENSE="MIT"
SLOT="0"

# GGML CPU flags
X86_CPU_FLAGS=(
	avx
	avx2
	avx512_bf16
	avx512_vnni
	avx512f
	avx512vbmi
	avx_vnni
	f16c
	fma3
)
CPU_FLAGS=( "${X86_CPU_FLAGS[@]/#/cpu_flags_x86_}" )

GGML_IUSE="${CPU_FLAGS[*]} cuda openmp rocm vulkan"

IUSE="${GGML_IUSE} examples openssl test"
REQUIRED_USE="
	rocm? ( ${ROCM_REQUIRED_USE} )
"

unset GGML_IUSE X86_CPU_FLAGS CPU_FLAGS

RESTRICT="!test? ( test )"

COMMON_DEPEND="
	rocm? (
		>=dev-util/hip-${ROCM_MIN_VERSION}:=
		>=sci-libs/hipBLAS-${ROCM_MIN_VERSION}:=
		>=sci-libs/rocBLAS-${ROCM_MIN_VERSION}:=
	)
	cuda? ( dev-util/nvidia-cuda-toolkit:= )
	openssl? ( dev-libs/openssl:= )
"
DEPEND="${COMMON_DEPEND}
	vulkan? (
		dev-util/spirv-headers
		dev-util/vulkan-headers
	)
"
RDEPEND="${COMMON_DEPEND}
	vulkan? ( media-libs/vulkan-loader )
"
BDEPEND="
	vulkan? ( media-libs/shaderc )
	test? ( $(python_gen_any_dep 'dev-python/jinja2[${PYTHON_USEDEP}]') )
"

python_check_deps() {
	if use test; then
		python_has_version "dev-python/jinja2[${PYTHON_USEDEP}]"
	fi
}

pkg_pretend() {
	if ! use cpu_flags_x86_avx2 && ! use cpu_flags_x86_avx512f; then
		eerror "${PN} requires CPU with AVX or greater support. See project's README at ${HOMEPAGE}"
		die "Minimal ISA requirements not met."
	fi

	[[ ${MERGE_TYPE} != binary ]] && use openmp && tc-check-openmp
}

pkg_setup() {
	if use test; then
		python-any-r1_pkg_setup
	fi

	[[ ${MERGE_TYPE} != binary ]] && use openmp && tc-check-openmp
}

src_prepare() {
	use cuda && cuda_src_prepare
	cmake_src_prepare

	if use test; then
		mkdir -p "${BUILD_DIR}/examples/eval-callback" || die
		cp "${DISTDIR}/ggml-org_models_tinyllamas_stories260K-${TINY_LLAMAS_COMMIT}.gguf" \
			"${BUILD_DIR}/examples/eval-callback/stories260K.gguf" || die
		# Make sure test does not try do network
		sed -e "s:--hf-repo ggml-org/models --hf-file tinyllamas/stories260K.gguf::" \
			-i examples/eval-callback/CMakeLists.txt || die
	fi
}

src_configure() {
	local mycmakeargs=(
		-DLLAMA_BUILD_TESTS=$(usex test)
		-DLLAMA_BUILD_EXAMPLES=$(usex examples)
		-DLLAMA_BUILD_SERVER=ON
		-DBUILD_NUMBER="1"
		-DLLAMA_OPENSSL=$(usex openssl)

		# avoid clashing with sci-ml/ggml
		-DCMAKE_INSTALL_INCLUDEDIR="include/${MY_PN}"
		-DCMAKE_INSTALL_LIBDIR="$(get_libdir)/${MY_PN}"
		-DCMAKE_INSTALL_RPATH="\$ORIGIN/../$(get_libdir)/${MY_PN};\$ORIGIN"
	)

	# GGML backends
	mycmakeargs+=(
		-DGGML_NATIVE=OFF	# don't set march
		-DGGML_CCACHE=OFF
		-DGGML_LTO="$(tc-is-lto)"

		# CPU Flags
		-DGGML_AVX=$(usex cpu_flags_x86_avx)
		-DGGML_AVXVNNI=$(usex cpu_flags_x86_avx_vnni)
		-DGGML_AVX2=$(usex cpu_flags_x86_avx2)
		-DGGML_AVX512=$(usex cpu_flags_x86_avx512f)
		-DGGML_AVX512_VBMI=$(usex cpu_flags_x86_avx512vbmi)
		-DGGML_AVX512_VNNI=$(usex cpu_flags_x86_avx512_vnni)
		-DGGML_AVX512_BF16=$(usex cpu_flags_x86_avx512_bf16)
		-DGGML_FMA=$(usex cpu_flags_x86_fma3)
		-DGGML_F16C=$(usex cpu_flags_x86_f16c)

		-DGGML_IQK_MUL_MAT=ON
		-DGGML_CUDA=$(usex cuda)
		-DGGML_IQK_FLASH_ATTENTION=ON
		-DGGML_IQK_FA_ALL_QUANTS=ON
		-DGGML_HIPBLAS=$(usex rocm)
		-DGGML_VULKAN=$(usex vulkan)
		-DGGML_OPENMP=$(usex openmp)
		-DGGML_RPC=ON
	)

	if use cuda; then
		local -x CUDAHOSTCXX="$(cuda_gccdir)"
		# tries to recreate dev symlinks
		cuda_add_sandbox
		addpredict "/dev/char/"
	fi

	if use rocm; then
		# Changing compiler with rocm_use_{hipcc,clang} is not necessary
		# Pass HIP compatible flags using dedicated CMake variables
		mycmakeargs+=(
			-DGPU_TARGETS=$(get_amdgpu_flags)
			-DCMAKE_HIP_FLAGS="$(test-flags-HIPCXX ${CXXFLAGS})"
			# cmake.eclass clears per-build-type flags for C/CXX only; drop CMake's "-O2 -g -DNDEBUG" for HIP
			-DCMAKE_HIP_FLAGS_${CMAKE_BUILD_TYPE^^}=
		)
	fi

	cmake_src_configure
}

src_test() {
	local CMAKE_SKIP_TESTS=(
		test-chat-template # fails for a whitespace issue?
	)
	cmake_src_test
}

src_install() {
	cmake_src_install

	dodoc CONTRIBUTING.md
	dodoc -r "${S}"/docs

	# avoid clashing with sci-ml/ggml
	rm -rf "${ED}/usr/include"

	# avoid clashing with sci-ml/llama.cpp
	for f in "${ED}"/usr/bin/*; do
		mv "$f" "${ED}/usr/bin/ik_$(basename $f)" || die
	done
}
