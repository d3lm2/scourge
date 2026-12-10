cmake_minimum_required(VERSION 3.10)

project(scourge)
project(scourge LANGUAGES CXX)
project(scourge VERSION 0.22.0)

#configure_file(src/projectVersion.h.in projectVersion.h)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS ON)

if( NOT CMAKE_BUILD_TYPE )
        set( CMAKE_BUILD_TYPE Release CACHE STRING "Choose the type of build." FORCE )
endif()

#needed to find the custom FindIrrlicht/FindADLMIDI modules,
#also under MSVC (find_package needs them on every platform)
set(CMAKE_MODULE_PATH ${CMAKE_CURRENT_SOURCE_DIR}/cmake)

if( NOT CMAKE_GENERATOR MATCHES "^Visual Studio" )
include(GNUInstallDirs)
endif()

message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "${CMAKE_HOST_SYSTEM_NAME} ${CMAKE_HOST_SYSTEM_PROCESSOR} ${CMAKE_CXX_COMPILER_ID}/${CMAKE_CXX_COMPILER_FRONTEND_VARIANT} => ${CMAKE_SYSTEM_NAME} ${CMAKE_SYSTEM_PROCESSOR} ${CMAKE_CXX_COMPILER_ID}/${CMAKE_CXX_COMPILER_FRONTEND_VARIANT}")

if( NOT CMAKE_OPTIMIZATION_LEVEL )
	set( CMAKE_OPTIMIZATION_LEVEL 3 CACHE STRING "Choose the optimization level of build." FORCE )
endif()

if( CMAKE_CXX_COMPILER_FRONTEND_VARIANT MATCHES "GNU|AppleClang" )
	if( NOT CMAKE_CROSSCOMPILING )
		add_compile_options(-march=native)
		if( CMAKE_SYSTEM_PROCESSOR MATCHES "x64|x86_64|AMD64|amd64")
			add_compile_options(-mfpmath=sse)
		endif()
	endif()
	if( CMAKE_BUILD_BINARY_STRIP )
		add_link_options(-Wl,-s)
	endif()

	if( CMAKE_BUILD_TYPE EQUAL Debug )
		add_compile_options(-g)
	endif()

	add_compile_options(-fpermissive)
	add_compile_options(-ftree-vectorize)
        #add_compile_options(-fno-rtti)
	#add_compile_options(-fno-exceptions)
	if(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
		add_compile_options(-Wno-gnu-alignof-expression)
        #else()  #28.11.2026: Maybe reenable later, adds a lot to the compile time which is an issue during development
                #add_compile_options(-fexpensive-optimizations)
	endif()
	if( CMAKE_CXX_COMPILER_ID MATCHES "AppleClang" )
		add_compile_options(-fopenmp)
	else()
		add_compile_options(-fopenmp-simd)
	endif()
        #add_compile_options(-fdata-sections)
        #add_compile_options(-ffunction-sections)
	add_link_options(-Wl,--gc-sections)
	#add_link_options(-Wl,--print-gc-sections)
	add_compile_options(-O${CMAKE_OPTIMIZATION_LEVEL})
	add_compile_options(-D_FILE_OFFSET_BITS=64)
elseif( CMAKE_CXX_COMPILER_FRONTEND_VARIANT MATCHES "MSVC" )
	if( NOT CMAKE_OPTIMIZATION_LEVEL )
		set( CMAKE_OPTIMIZATION_LEVEL 2 CACHE STRING "Choose the optimization level." FORCE )
	endif()
	add_compile_options(/O${CMAKE_OPTIOMIZATION_LEVEL})
	string(REPLACE "/RTC1" "" CMAKE_C_FLAGS_DEBUG "${CMAKE_C_FLAGS_DEBUG}")
	string(REPLACE "/RTC1" "" CMAKE_C_FLAGS "${CMAKE_C_FLAGS}")
	add_compile_options(/openmp:experimental)
	add_compile_options(/Zc:__cplusplus)
        #add_compile_options(/std:c++latest)
	add_compile_options(/Z7)
	add_compile_options(/Gy)					# Function-level linking (puts each function in its own section)
	add_compile_options(/Gw)					# Optimize global data (puts each variable in its own section)
	if (NOT CMAKE_CROSSCOMPILING)
		if (CMAKE_VS_PLATFORM_NAME MATCHES "x64|Win32")
			#add_compile_options(/Gv)
		endif()
	endif()
	if (CMAKE_BUILD_TYPE MATCHES ReleaseStrip)
		add_link_options(/DEBUG:NONE)
		add_link_options(/OPT:REF)				# Eliminate unreferenced functions and data
		add_link_options(/VERBOSE:REF)				# Print out everything the linker throws away
	endif()
	if (CMAKE_BUILD_TYPE MATCHES Debug)
		add_compile_options(/Zi)
		add_link_options(/DEBUG:FULL)
	endif()
	add_link_options(/INCREMENTAL:NO)
else()
	message(FATAL_ERROR "C++ Compiler Frontend Variant not supported!")
endif()

add_compile_definitions(_CRT_SECURE_NO_WARNINGS)
add_compile_definitions(_CRT_NONSTDC_NO_DEPRECATE)

FILE(GLOB_RECURSE SCOURGE_COMMON_SOURCES lib/common/*.cpp lib/common/*.h)
FILE(GLOB_RECURSE SCOURGE_SOURCES src/*.cpp src/*.h)

find_package(ZLIB REQUIRED)
find_package(OpenGL REQUIRED)
find_package(Squirrel REQUIRED)
find_package(Freetype REQUIRED)
find_package(Threads REQUIRED)
find_package(SDL REQUIRED)
find_package(SDL_ttf REQUIRED)
find_package(SDL_net REQUIRED)
find_package(SDL_image REQUIRED)
find_package(SDL_mixer REQUIRED)
#find_package(wxWidgets REQUIRED COMPONENTS core base)

set(EXECUTABLE_OUTPUT_PATH "build")

add_library(scourgeCommon STATIC ${SCOURGE_COMMON_SOURCES})
target_include_directories(scourgeCommon PUBLIC
	$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/src>
	$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/lib>
)
TARGET_LINK_LIBRARIES(scourgeCommon SDL::SDL)

add_executable(${PROJECT_NAME} ${SCOURGE_SOURCES})
target_include_directories(${PROJECT_NAME} PUBLIC
	$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/src>
	$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/lib>
	"${PROJECT_BINARY_DIR}"
	Freetype::Freetype
	OpenGL::OpenGL
	OpenGL::GLU
	SDL::SDL
	SDL_ttf
	SDL_net
	SDL_image
	SDL_mixer
	ZLIB::ZLIB
)

TARGET_LINK_LIBRARIES(${PROJECT_NAME} ZLIB::ZLIB)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} OpenGL::OpenGL OpenGL::GLU)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} Freetype::Freetype)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} SDL::SDL)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} SDL_ttf)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} SDL_net)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} SDL_image)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} SDL_mixer)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} squirrel3 sqstdlib3)
TARGET_LINK_LIBRARIES(${PROJECT_NAME} scourgeCommon)

#file(COPY ${CMAKE_SOURCE_DIR}/shaders/ DESTINATION ${CMAKE_BINARY_DIR}/build/shaders/)
