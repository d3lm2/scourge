
function(add_scourge_library target_name)
	set(options)
	set(oneValueArgs DIRECTORY)
	set(multiValueArgs DEPENDS)
	cmake_parse_arguments(
		PARSE_ARGV 1
		ARG
		"${options}"
		"${oneValueArgs}"
		"${multiValueArgs}"
	)	
	FILE(GLOB_RECURSE SCOURGE_${target_name}_SOURCES ${ARG_DIRECTORY}/*.cpp ${ARG_DIRECTORY}/*.h)
	add_library(${target_name} STATIC ${SCOURGE_${target_name}_SOURCES})
	target_include_directories(${target_name} PUBLIC
		$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/src>
		$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/lib>
	)
	
	foreach(src in LISTS ARG_DEPENDS)
		TARGET_LINK_LIBRARIES(${target_name} src)
		target_include_directories(${target_name} PUBLIC src)
	endforeach()
endfunction()

function(add_scourge_executable target_name)
	set(options)
	set(oneValueArgs DIRECTORY)
	set(multiValueArgs DEPENDS)
	cmake_parse_arguments(
		PARSE_ARGV 1
		ARG
		"${options}"
		"${oneValueArgs}"
		"${multiValueArgs}"
	)	
	FILE(GLOB_RECURSE SCOURGE_${target_name}_SOURCES ${ARG_DIRECTORY}/*.cpp ${ARG_DIRECTORY}/*.h)
	add_executable(${target_name} ${SCOURGE_${target_name}_SOURCES})
	target_include_directories(${target_name} PUBLIC
		$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/src>
		$<BUILD_INTERFACE:${CMAKE_SOURCE_DIR}/lib>
		"${PROJECT_BINARY_DIR}"
	)
	
	foreach(src in LISTS ARG_DEPENDS)
		TARGET_LINK_LIBRARIES(${target_name} src)
		target_include_directories(${target_name} PUBLIC src)
	endforeach()
endfunction()

