cmake_minimum_required(VERSION 3.10)

project(scourge)
project(scourge LANGUAGES CXX)
project(scourge VERSION 0.22.1)

#configure_file(src/projectVersion.h.in projectVersion.h)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS ON)

include(cmake/DetectPlatform.cmake)
include(cmake/AddScourgeComponent.cmake)
include(cmake/GettextTranslate.cmake)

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

link_directories(${SDL_LIBRARY_DIRS} OpenGL::OpenGL OpenGL::GLU ZLIB::ZLIB Freetype::Freetype SDL_ttf SDL_net SDL_image SDL_mixer)
link_libraries(${SDL_LIBRARIES} OpenGL::OpenGL OpenGL::GLU ZLIB::ZLIB Freetype::Freetype SDL_ttf SDL_net SDL_image SDL_mixer)
include_directories(${SDL_INCLUDE_DIRS} Gettext::Gettext OpenGL::OpenGL OpenGL::GLU ZLIB::ZLIB Freetype::Freetype SDL_ttf SDL_net SDL_image SDL_mixer)

add_scourge_library   (ScourgeCommon   DIRECTORY lib/common    DEPENDS )
add_scourge_library   (ScourgeIo       DIRECTORY lib/io        DEPENDS )
add_scourge_library   (ScourgeEvents   DIRECTORY lib/events    DEPENDS )
add_scourge_library   (Sqbinding       DIRECTORY lib/sqbinding DEPENDS squirrel3 sqstdlib3)
add_scourge_library   (ScourgeFreeType DIRECTORY lib/freetype  DEPENDS Freetype::Freetype)
add_scourge_library   (ScourgeRpg      DIRECTORY lib/rpg       DEPENDS )
add_scourge_library   (ScourgeGui      DIRECTORY lib/gui       DEPENDS SDL_image )
add_scourge_library   (ScourgeRender   DIRECTORY lib/render    DEPENDS SDL_image OpenGL::OpenGL OpenGL::GLU)
add_scourge_library   (ScourgeNet      DIRECTORY lib/net       DEPENDS SDL_net)
add_scourge_library   (ScourgeTest     DIRECTORY lib/test      DEPENDS )
add_scourge_executable(${PROJECT_NAME} DIRECTORY src           DEPENDS ScourgeCommon Sqbinding ScourgeIo ScourgeFreeType ScourgeRpg ScourgeRender ScourgeGui ScourgeEvents ScourgeNet ScourgeTest)

if(BUILD_TOOLS AND wxWidgets_FOUND)
find_package(wxWidgets REQUIRED COMPONENTS core base)
add_scourge_executable(scourge_tools   DIRECTORY tools         DEPENDS ScourgeCommon Sqbinding ScourgeIo ScourgeFreeType ScourgeRpg ScourgeRender ScourgeGui ScourgeEvents ScourgeNet ScourgeTest wxWidgets::wxWidgets)
endif()

install(DIRECTORY ${CMAKE_SOURCE_DIR}/data/ DESTINATION ${CMAKE_INSTALL_FULL_DATAROOTDIR}/games/${PROJECT_NAME})
