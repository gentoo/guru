# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..15} )
ROCM_VERSION=10.0  # controls AMDGPU_TARGETS
ROCM_MIN_VERSION=6.3  # src/ggml-hip/CMakeList.txt

inherit cmake cuda flag-o-matic python-any-r1 rocm toolchain-funcs

MY_PN="${PN/-/.}"
TINY_LLAMAS_COMMIT="99dd1a73db5a37100bd4ae633f4cfce6560e1567"

# The Vulkan backend builds a private, static Shaderc. Keep these in sync with
# ggml/src/ggml-vulkan/cmake/shaderc/sources.json
SHADERC_COMMIT="b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc"
GLSLANG_COMMIT="e1b562a8bed273a02f30b59b66a5d499793cede5"
SPIRV_TOOLS_COMMIT="ef96ed763b43b59b33b31b362f09a02b729fa1c9"
SPIRV_HEADERS_COMMIT="04fd3caa1e8267e4d95c806cad901181728e1006"

DESCRIPTION="Port of Facebook's LLaMA model in C/C++"
HOMEPAGE="https://llama.app/"

if [[ ${PV} == *9999* ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/ggml-org/llama.cpp.git"
	LLAMA_BUILD_IS_DEV=ON
	LLAMA_BUILD_NUMBER="b0000"
	LLAMA_UI_VERSION="b12977"
	MY_PV="${PV}"
else
	if [[ $(ver_cut 4) == "p" ]]; then
		LLAMA_BUILD_IS_DEV=ON
		LLAMA_BUILD_NUMBER="b$(ver_cut 5)"
		MY_PV="${LLAMA_BUILD_NUMBER}"
		S="${WORKDIR}/${MY_PN}-${MY_PV}"
	else
		LLAMA_BUILD_IS_DEV=OFF
		# Set from https://github.com/ggml-org/llama.cpp/releases/download/v${PV}/nightly-tag.txt
		LLAMA_BUILD_NUMBER="b12977"
		MY_PV="v${PV}"
		S="${WORKDIR}/${MY_PN}-${PV}"
	fi
	LLAMA_UI_VERSION="${LLAMA_BUILD_NUMBER}"
	SRC_URI="https://github.com/ggml-org/llama.cpp/archive/refs/tags/${MY_PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

MODEL_STORIES15M_URI="
	https://huggingface.co/ggml-org/tiny-llamas/resolve/${TINY_LLAMAS_COMMIT}/stories15M-q4_0.gguf
		-> ggml-org_models_tinyllamas_stories15M-q4_0-${TINY_LLAMAS_COMMIT}.gguf
"

SRC_URI+="
	examples? ( ${MODEL_STORIES15M_URI} )
	test? ( ${MODEL_STORIES15M_URI} )
	vulkan? (
		https://github.com/google/shaderc/archive/${SHADERC_COMMIT}.tar.gz
			-> shaderc-${SHADERC_COMMIT}.tar.gz
		https://github.com/KhronosGroup/glslang/archive/${GLSLANG_COMMIT}.tar.gz
			-> glslang-${GLSLANG_COMMIT}.tar.gz
		https://github.com/KhronosGroup/SPIRV-Tools/archive/${SPIRV_TOOLS_COMMIT}.tar.gz
			-> SPIRV-Tools-${SPIRV_TOOLS_COMMIT}.tar.gz
		https://github.com/KhronosGroup/SPIRV-Headers/archive/${SPIRV_HEADERS_COMMIT}.tar.gz
			-> SPIRV-Headers-${SPIRV_HEADERS_COMMIT}.tar.gz
	)
	web? (
		https://github.com/ggml-org/llama.cpp/releases/download/${LLAMA_UI_VERSION}/llama-${LLAMA_UI_VERSION}-ui.tar.gz
	)
"

LICENSE="MIT vulkan? ( Apache-2.0 BSD )"
SLOT="0"

# GGML CPU flags
X86_CPU_FLAGS=(
	amx_bf16
	amx_int8
	amx_tile
	avx
	avx2
	avx512_bf16
	avx512_vnni
	avx512f
	avx512vbmi
	avx_vnni
	bmi2
	f16c
	fma3
	sse4_2
)
CPU_FLAGS=( "${X86_CPU_FLAGS[@]/#/cpu_flags_x86_}" )

# GGML BLAS backends
BLAS_BACKENDS="blis openblas"

GGML_IUSE="blas flexiblas ${BLAS_BACKENDS} ${CPU_FLAGS[*]} cuda opencl openmp rocm vulkan"

IUSE="${GGML_IUSE} examples openssl test +web"
REQUIRED_USE="
	blas? ( ?? ( ${BLAS_BACKENDS} ) )
	rocm? ( ${ROCM_REQUIRED_USE} )
"

unset BLAS_BACKENDS GGML_IUSE X86_CPU_FLAGS CPU_FLAGS

RESTRICT="!test? ( test )"

COMMON_DEPEND="
	blas? (
		virtual/blas[flexiblas=]
		flexiblas? ( sci-libs/flexiblas:=[blis?,openblas?,openmp?] )
		!flexiblas? (
			blis? ( sci-libs/blis:=[openmp?] )
			openblas? ( sci-libs/openblas:=[openmp?] )
		)
	)
	rocm? (
		>=dev-util/hip-${ROCM_MIN_VERSION}:=
		>=sci-libs/hipBLAS-${ROCM_MIN_VERSION}:=
		>=sci-libs/rocBLAS-${ROCM_MIN_VERSION}:=
	)
	cuda? ( dev-util/nvidia-cuda-toolkit:= )
	openssl? ( dev-libs/openssl:= )
"
DEPEND="${COMMON_DEPEND}
	opencl? ( dev-util/opencl-headers )
	vulkan? ( dev-util/vulkan-headers )
"
RDEPEND="${COMMON_DEPEND}
	opencl? ( dev-libs/opencl-icd-loader )
	vulkan? ( media-libs/vulkan-loader )
"
BDEPEND="
	opencl? ( ${PYTHON_DEPS} )
	vulkan? ( ${PYTHON_DEPS} )
	test? ( $(python_gen_any_dep 'dev-python/jinja2[${PYTHON_USEDEP}]') )
"

python_check_deps() {
	if use test; then
		python_has_version "dev-python/jinja2[${PYTHON_USEDEP}]"
	fi
}

pkg_pretend() {
	[[ ${MERGE_TYPE} != binary ]] && use openmp && tc-check-openmp
}

pkg_setup() {
	if use opencl || use test || use vulkan; then
		python-any-r1_pkg_setup
	fi

	[[ ${MERGE_TYPE} != binary ]] && use openmp && tc-check-openmp
}

src_unpack() {
	[[ ${PV} == *9999* ]] && git-r3_src_unpack
	default
}

src_prepare() {
	use cuda && cuda_src_prepare

	cmake_src_prepare

	if use examples || use test; then
		mkdir -p "${BUILD_DIR}/tinyllamas" || die
		cp "${DISTDIR}/ggml-org_models_tinyllamas_stories15M-q4_0-${TINY_LLAMAS_COMMIT}.gguf" \
			"${BUILD_DIR}/stories15M-q4_0.gguf" || die
	fi

	if use web; then
		# Move web UI assets where they belong, bug #979245
		mkdir -p "${S}"/tools/ui || die
		cp -a "${WORKDIR}/llama-${LLAMA_UI_VERSION}" "${S}/ui/apps/chat/dist/" || die
	fi

	if use vulkan; then
		# Assemble a Shaderc tree with its third_party deps, so the
		# Vulkan backend does not try to download them at build time
		local commit
		for commit in ${SHADERC_COMMIT} ${GLSLANG_COMMIT} ${SPIRV_TOOLS_COMMIT} ${SPIRV_HEADERS_COMMIT}; do
			grep -q "${commit}" "${S}"/ggml/src/ggml-vulkan/cmake/shaderc/sources.json ||
				die "Shaderc commits are out of sync with upstream sources.json"
		done
		local shaderc_dir="${WORKDIR}/shaderc-${SHADERC_COMMIT}"
		mkdir -p "${shaderc_dir}"/third_party || die
		mv "${WORKDIR}"/glslang-${GLSLANG_COMMIT} "${shaderc_dir}"/third_party/glslang || die
		mv "${WORKDIR}"/SPIRV-Tools-${SPIRV_TOOLS_COMMIT} "${shaderc_dir}"/third_party/spirv-tools || die
		mv "${WORKDIR}"/SPIRV-Headers-${SPIRV_HEADERS_COMMIT} "${shaderc_dir}"/third_party/spirv-headers || die
	fi
}

src_configure() {
	local mycmakeargs=(
		-DLLAMA_BUILD_IS_DEV=${LLAMA_BUILD_IS_DEV}
		-DLLAMA_BUILD_TESTS=$(usex test)
		-DLLAMA_BUILD_EXAMPLES=$(usex examples)
		-DLLAMA_BUILD_SERVER=ON
		-DLLAMA_BUILD_UI="$(usex web)"
		-DLLAMA_TESTS_INSTALL=OFF
		-DBUILD_NUMBER="${LLAMA_BUILD_NUMBER}"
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
		-DGGML_LTO=OFF	# respect user's LTO flags

		# CPU Flags
		-DGGML_SSE42=$(usex cpu_flags_x86_sse4_2)
		-DGGML_AVX=$(usex cpu_flags_x86_avx)
		-DGGML_AVX_VNNI=$(usex cpu_flags_x86_avx_vnni)
		-DGGML_AVX2=$(usex cpu_flags_x86_avx2)
		-DGGML_BMI2=$(usex cpu_flags_x86_bmi2)
		-DGGML_AVX512=$(usex cpu_flags_x86_avx512f)
		-DGGML_AVX512_VBMI=$(usex cpu_flags_x86_avx512vbmi)
		-DGGML_AVX512_VNNI=$(usex cpu_flags_x86_avx512_vnni)
		-DGGML_AVX512_BF16=$(usex cpu_flags_x86_avx512_bf16)
		-DGGML_FMA=$(usex cpu_flags_x86_fma3)
		-DGGML_F16C=$(usex cpu_flags_x86_f16c)
		-DGGML_AMX_TILE=$(usex cpu_flags_x86_amx_tile)
		-DGGML_AMX_INT8=$(usex cpu_flags_x86_amx_int8)
		-DGGML_AMX_BF16=$(usex cpu_flags_x86_amx_bf16)

		-DGGML_BLAS=$(usex blas)
		-DGGML_CUDA=$(usex cuda)
		-DGGML_HIP=$(usex rocm)
		-DGGML_VULKAN=$(usex vulkan)
		-DGGML_VULKAN_SHADERC_SOURCE_DIR="$(usex vulkan "${WORKDIR}/shaderc-${SHADERC_COMMIT}" "")"
		-DGGML_OPENMP=$(usex openmp)
		-DGGML_RPC=ON
		-DGGML_OPENCL=$(usex opencl)
	)

	if use blas; then
		if use flexiblas ; then
			mycmakeargs+=(
				-DGGML_BLAS_VENDOR="FlexiBLAS"
			)
		elif use blis ; then
			mycmakeargs+=(
				-DGGML_BLAS_VENDOR="FLAME"
			)
		elif use openblas ; then
			mycmakeargs+=(
				-DGGML_BLAS_VENDOR="OpenBLAS"
			)
		else
			mycmakeargs+=(
				-DGGML_BLAS_VENDOR=Generic
				# https://cmake.org/cmake/help/latest/module/FindBLAS.html
				-DBLA_PREFER_PKGCONFIG=ON
				-DBLA_PKGCONFIG_BLAS=cblas
			)
		fi
	fi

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
		test-download-model  # due to network sandbox
		test-arg-parser      # due to network sandbox in download functions test
		test-conversion-fp8  # requires installing llama-cpp-scripts project
		test-kv-cache-scales # requires installing llama-cpp-scripts project
	)
	cmake_src_test
}

src_install() {
	cmake_src_install

	dodoc CODEOWNERS CONTRIBUTING.md SECURITY.md
	dodoc -r "${S}"/docs
	dodoc "${S}"/tools/*/README.md
}
