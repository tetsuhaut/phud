cmake_minimum_required(VERSION 4.1.0)

project(Poker_Head-Up_Display
 VERSION 0.0.2
 LANGUAGES CXX
)

# uncomment in case we want to know where CMake is looking for packages
#set(CMAKE_FIND_DEBUG_MODE 1)

# to generate a file 'compile_commands.json' to be used by include-what-you-use
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# building in-tree is not allowed
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_BINARY_DIR)
  message(FATAL_ERROR "Prevented in-tree built. Remove CMakeCache.txt, the CMakeFiles directory and create a build directory outside of the source code and call cmake from there.")
endif()

# set build type, "Debug" by default
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "build type (one of Debug, RelWithDebInfo, Release, MinSizeRel)" FORCE)
endif()

# use the UTF-8 encoding internally
option(CMAKE_ENCODING_UTF8 "Use UTF-8 encoding internally." ON)
option(PHUD_MSVC_ANALYZE "MSVC only: static analysis with /analyze and the C++ Core Check" OFF)

# use ISO C++
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
# set C++ version
set(CMAKE_CXX_STANDARD 23)
# use C++23 modules
set(CMAKE_CXX_SCAN_FOR_MODULES ON)

message(STATUS "=== Environment Detection ===")
message(STATUS "WIN32: ${WIN32}")
message(STATUS "MSVC: ${MSVC}")
message(STATUS "MSVC_IDE: ${MSVC_IDE}")
message(STATUS "MSVC_VERSION: ${MSVC_VERSION}")
message(STATUS "MINGW: ${MINGW}")
message(STATUS "CYGWIN: ${CYGWIN}")
message(STATUS "UNIX: ${UNIX}")
message(STATUS "APPLE: ${APPLE}")
message(STATUS "CMAKE_CXX_COMPILER_ID: ${CMAKE_CXX_COMPILER_ID}")
message(STATUS "CMAKE_CXX_SIMULATE_ID: ${CMAKE_CXX_SIMULATE_ID}")
message(STATUS "CMAKE_GENERATOR: ${CMAKE_GENERATOR}")

# Note: when using Ninja with MSVC, /showIncludes is required for dependency tracking

# Configure the compiler with the maximum number of warnings
if(MSVC)
  message("detected MSVC compiler")
  # link statically with the compiler C runtime
  set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
  if(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    message("detected MSVC + clang compiler")
    add_link_options(--target=x86_64-pc-windows-msvc)
    # Store warning flags in a variable to apply only to project targets
    set(PROJECT_WARNING_FLAGS
                        --target=x86_64-pc-windows-msvc
                        /W4 # compile with lots of warnings
                        -Wall # most common warnings
                        -Wextra # additionnal warnings
                        -Wpedantic # unnecessary warnings
                        -Weverything # in addition, all of the Clang warnings
                        -Werror=conversion # implicit conversion as ERROR
                        -Werror=sign-conversion # signed/unsigned conversion as ERROR
                        -Werror=float-conversion # float conversion as ERROR
                        -Werror=implicit-int-conversion # implicit int conversion as ERROR
                        -Wno-c++98-compat # disable C++98 compatibility warnings
                        -Wno-c++98-compat-pedantic # disable C++98 compatibility warnings
                        -Wno-padded # disable padding warnings as too verbose
                        -Wno-switch-default # disable switch default warning for enums with all cases covered
                        /sdl) # add the Security Development Lifecycle checks : more warnings
    # Apply basic compilation options globally
    add_compile_options(/utf-8 # use UTF-8 for source and execution
                        /MP # compile using multi processor
                        /Gy # the linker will remove unused functions
                        /EHsc # use standard exceptions
                        /Zc:__cplusplus #ask the compiler to fix the __cplusplus macro
                        /guard:cf # enable Control Flow Guard
                        /experimental:external # enable external headers support
                        /external:anglebrackets # treat angle-bracket includes as external
                        /external:W0 # no warnings for external headers
                        /std:c++latest) # use the latest features
  else()
    # Store warning flags in a variable to apply only to project targets
    set(PROJECT_WARNING_FLAGS
                        /W4 # compile with lots of warnings
                        /we4242 # implicit conversion - treat as ERROR
                        /we4244 # conversion from 'type1' to 'type2', possible loss of data - ERROR
                        /we4245 # signed/unsigned mismatch - ERROR
                        /we4267 # conversion from 'size_t' to 'type', possible loss of data - ERROR
                        # Note: /we4365 removed as it causes errors in Boost headers even when marked as external
                        /w14365 # signed/unsigned mismatch in action - WARNING only (not error)
                        /w14254 # type annotation
                        /w14263 # buffer overflow
                        /w14265 # missing virtual destructor
                        /w14287 # unexpected dependencies
                        /w14296 # say when an expression is always false
                        /w14311 # pointer truncation
                        /w14545 # ill-formed comma expression
                        /w14546 # another ill-formed comma expression
                        /w14547 # yet another ill-formed comma expression
                        /w14549 # yet another ill-formed comma expression
                        /w14555 # expression has no effect
                        /w14619 # #pragma warning : there is no warning number 'number'
                        /w14640 # construction of local static object is not thread-safe
                        /w14826 # conversion from 'type1' to 'type2' is sign-extended
                        /w14905 # wide string literal cast to 'LPSTR'
                        /w14906 # unsafe cast
                        /w14928 # illegal copy-initialization
                        /w35038 # members are ordered differently from their initialization order
                        /we4289) # compile warnings configured
    if(PHUD_MSVC_ANALYZE)
      message("MSVC static analysis enabled")
      list(APPEND PROJECT_WARNING_FLAGS
                  /analyze # static code analysis (C6xxx: uninitialized memory, null pointer...)
                  /analyze:external- # no static analysis for external headers
                  "SHELL:/analyze:plugin EspXEngine.dll" # C++ Core Check (C26xxx)
                  /wd26446 # disable prefer gsl::at() to operator[]: the STL hardening checks bounds
                  /wd26821 # disable prefer gsl::span to std::span: the STL hardening checks bounds
                  /wd26455 # disable default constructors should not throw: ours allocate memory
                  )
    endif()
    # Apply basic compilation options globally (non-warning related)
    add_compile_options(/utf-8 # use UTF-8 for source and execution
                        /MP # compile using multi processor
                        /Gy # the linker will remove unused functions
                        /EHsc # use standard exceptions
                        /Zc:__cplusplus #ask the compiler to fix the __cplusplus macro
                        /guard:cf # enable Control Flow Guard
                        /sdl # enable additional security checks
                        /experimental:external # enable external headers support
                        /external:anglebrackets # treat angle-bracket includes as external
                        /external:W0 # no warnings for external headers
                        /std:c++latest) # use the latest features
  endif()
elseif((CMAKE_CXX_COMPILER_ID MATCHES "Clang")  AND (CMAKE_CXX_SIMULATE_ID STREQUAL "GNU"))
  message("detected GCC + Clang compiler")
  # Store warning flags in a variable to apply only to project targets
  set(PROJECT_WARNING_FLAGS
                      -Wall # compile with lots of warnings
                      -Wcast-align
                      -Werror=conversion # implicit conversion as ERROR
                      -Werror=sign-conversion # signed/unsigned conversion as ERROR
                      -Werror=float-conversion # float conversion as ERROR
                      -Wdouble-promotion
                      -Wduplicated-branches
                      -Wduplicated-cond
                      -Weffc++
                      -Werror=unused-function
                      -Wextra
                      -Wextra-semi
                      -Wformat=2
                      -Wlogical-op
                      -Wmisleading-indentation
                      -Wno-deprecated
                      -Wnon-virtual-dtor
                      -Wnull-dereference
                      -Wold-style-cast
                      -Woverloaded-virtual
                      -Wpedantic
                      -Wshadow
                      -Wsuggest-override
                      -Wswitch-enum
                      -Wno-switch-default
                      -Wunused
                      -Wuseless-cast
                      -Wvla
                      -pedantic
                      -pedantic-errors)
  # Apply encoding and other non-warning options globally
  add_compile_options(-fexec-charset=UTF-8
                      -finput-charset=UTF-8
                      -fno-elide-type
                      -fsafe-buffer-usage-suggestions
                      # security options: same as for GCC MinGW
                      -fstack-protector-strong # stack overflow protection
                      # buffer overflow detection. Only active with optimization (-O1 or more)
                      -D_FORTIFY_SOURCE=3
                      # STL hardening: bounds checks for operator[], front()... like _MSVC_STL_HARDENING
                      -D_GLIBCXX_ASSERTIONS
                      -ftrivial-auto-var-init=zero # uninitialized local variables are set to 0
                      -fPIE) # Position Independent Executable
  # Security link options: same as for GCC MinGW
  add_link_options(-Wl,--dynamicbase # ASLR
                   -Wl,--high-entropy-va # 64-bit ASLR
                   -Wl,--nxcompat # DEP
                   -pie) # Position Independent Executable
elseif(MINGW)
  message("detected GCC MinGW compiler")
  # Store warning flags in a variable to apply only to project targets
  set(PROJECT_WARNING_FLAGS
                      -Wall
                      -Wcast-align
                      -Werror=conversion # implicit conversion as ERROR
                      -Werror=sign-conversion # signed/unsigned conversion as ERROR
                      -Werror=float-conversion # float conversion as ERROR
                      -Wdouble-promotion
                      -Wduplicated-branches
                      -Wduplicated-cond
                      -Weffc++
                      -Werror=unused-function
                      -Wextra
                      -Wextra-semi
                      -Wformat=2
                      -Wlogical-op
                      -Wmisleading-indentation
                      -Wno-deprecated
                      -Wnon-virtual-dtor
                      -Wnull-dereference
                      -Wold-style-cast
                      -Woverloaded-virtual
                      -Wpedantic
                      -Wshadow
                      -Wsuggest-override
                      -Wswitch-enum
                      -Wunused
                      -Wuseless-cast
                      -Wvla
                      -pedantic
                      -pedantic-errors)
  # Apply encoding and security options globally (non-warning related)
  add_compile_options(-fexec-charset=UTF-8
                      -finput-charset=UTF-8
                      -fno-elide-type
                      -fstack-protector-strong # stack overflow protection
                      # buffer overflow detection. Only active with optimization (-O1 or more)
                      -D_FORTIFY_SOURCE=3
                      # STL hardening: bounds checks for operator[], front()...
                      -D_GLIBCXX_ASSERTIONS
                      -ftrivial-auto-var-init=zero # uninitialized local variables are set to 0
                      -fPIE) # Position Independent Executable
  # Security link options for GCC/MinGW
  add_link_options(-Wl,--dynamicbase # ASLR
                   -Wl,--high-entropy-va # 64-bit ASLR
                   -Wl,--nxcompat # DEP
                   -pie) # Position Independent Executable
else()
  message(WARNING "Unknown compiler: ${CMAKE_CXX_COMPILER_ID}")
  set(MY_COMPILER_TYPE "UNKNOWN")
endif()

message("Compiler detection done.")

# where to produce executables and libraries
set(EXECUTABLE_OUTPUT_PATH ${PROJECT_BINARY_DIR}/bin/${CMAKE_BUILD_TYPE})
set(LIBRARY_OUTPUT_PATH ${PROJECT_BINARY_DIR}/lib/${CMAKE_BUILD_TYPE})

# build the mainLib main library with all the src/main/cpp files excepted those containing entry points
file(GLOB_RECURSE mainLibSourceFiles src/main/cpp/*)
list(REMOVE_ITEM mainLibSourceFiles ${CMAKE_SOURCE_DIR}/src/main/cpp/phud/phud.cpp)
list(REMOVE_ITEM mainLibSourceFiles ${CMAKE_SOURCE_DIR}/src/main/cpp/dbgen/dbgen.cpp)
list(REMOVE_ITEM mainLibSourceFiles ${CMAKE_SOURCE_DIR}/src/main/cpp/guiDryRun/guiDryRun.cpp)
add_library(mainLib ${mainLibSourceFiles})

# with libstdc++, std::print() is implemented in the separate libstdc++exp library
target_link_libraries(mainLib PUBLIC $<$<CXX_COMPILER_ID:GNU>:stdc++exp>)
target_include_directories(mainLib PRIVATE src/main/cpp)
# Apply warning flags only to this target (not to dependencies like Boost)
if(DEFINED PROJECT_WARNING_FLAGS)
  target_compile_options(mainLib PRIVATE ${PROJECT_WARNING_FLAGS})
endif()

# build the phud GUI executable, it uses the main lib
file(GLOB_RECURSE phudSourceFiles ${CMAKE_SOURCE_DIR}/src/main/cpp/phud/*)
# if on Windows, 'WIN32' makes the program not show console (/SUBSYSTEM:WINDOWS)
add_executable(phud WIN32 ${phudSourceFiles})
# add_executable(phud ${phudSourceFiles})
target_include_directories(phud PRIVATE src/main/cpp)
target_link_libraries(phud PRIVATE mainLib)
# Apply warning flags only to this target (not to dependencies like Boost)
if(DEFINED PROJECT_WARNING_FLAGS)
  target_compile_options(phud PRIVATE ${PROJECT_WARNING_FLAGS})
endif()

# build the dbgen database generator executable, it uses the main lib
file(GLOB_RECURSE dbgenSourceFiles src/main/cpp/dbgen/*)
add_executable(dbgen ${dbgenSourceFiles})
target_include_directories(dbgen PRIVATE src/main/cpp)
target_link_libraries(dbgen PRIVATE mainLib)
# Apply warning flags only to this target (not to dependencies like Boost)
if(DEFINED PROJECT_WARNING_FLAGS)
  target_compile_options(dbgen PRIVATE ${PROJECT_WARNING_FLAGS})
endif()

# build the guiDryRun executable, it uses the main lib
file(GLOB_RECURSE guiDryRunSourceFiles src/main/cpp/guiDryRun/*)
add_executable(guiDryRun ${guiDryRunSourceFiles})
target_include_directories(guiDryRun PRIVATE src/main/cpp)
target_link_libraries(guiDryRun PRIVATE mainLib)
# Apply warning flags only to this target (not to dependencies like Boost)
if(DEFINED PROJECT_WARNING_FLAGS)
  target_compile_options(guiDryRun PRIVATE ${PROJECT_WARNING_FLAGS})
endif()

# build the unitTests executable, it uses the main lib
file(GLOB_RECURSE testSourceFiles src/test/cpp/*)
add_executable(unitTests ${testSourceFiles})
target_include_directories(unitTests PRIVATE src/main/cpp)
target_link_libraries(unitTests PRIVATE mainLib)
# Apply warning flags only to this target (not to dependencies like Boost)
if(DEFINED PROJECT_WARNING_FLAGS)
  target_compile_options(unitTests PRIVATE ${PROJECT_WARNING_FLAGS})
endif()

# pass informations to the source code
# on Windows, avoid interference between min and max macros and std::numeric_limits<>
target_compile_definitions(mainLib PUBLIC NOMINMAX)
target_compile_definitions(unitTests PUBLIC NOMINMAX)
# provide application version number and name
target_compile_definitions(mainLib PUBLIC PHUD_APP_VERSION="${CMAKE_PROJECT_VERSION}")
target_compile_definitions(mainLib PUBLIC PHUD_APP_NAME_SHORT="phud")
target_compile_definitions(mainLib PUBLIC PHUD_APP_NAME_LONG="Poker Head-Up Display")
# tell the test code where the source code is
target_compile_definitions(unitTests PRIVATE PHUD_MAIN_SRC_DIR="${CMAKE_SOURCE_DIR}/src/main/cpp/")
target_compile_definitions(unitTests PRIVATE PHUD_TEST_RESOURCE_DIR="${CMAKE_SOURCE_DIR}/src/test/resources/")
target_compile_definitions(unitTests PRIVATE PHUD_TEST_SRC_DIR="${CMAKE_SOURCE_DIR}/src/test/cpp/")

################################################################################
# libraries configuration
################################################################################

################################################################################
# will use the Boost libraries, so configure the project for it
# needs to have Boost_DIR as an environment variable pointing to the dir where
# the library has been installed
# https://github.com/boostorg/test
################################################################################
# disable auto linking
add_definitions(-DBOOST_ALL_NO_LIB)

# use static linking, requires the IDE project to use static runtime
set(Boost_USE_STATIC_LIBS ON)
set(Boost_USE_MULTITHREADED ON)
set(Boost_USE_STATIC_RUNTIME ON)
set(Boost_NO_SYSTEM_PATHS ON)

# specify which libraries to link with and corresponding include files
find_package(Boost CONFIG 1.89.0 REQUIRED COMPONENTS unit_test_framework)

# Mark Boost headers as SYSTEM to suppress warnings from external code
target_include_directories(mainLib SYSTEM PRIVATE ${Boost_INCLUDE_DIRS})
target_include_directories(phud SYSTEM PRIVATE ${Boost_INCLUDE_DIRS})
target_include_directories(dbgen SYSTEM PRIVATE ${Boost_INCLUDE_DIRS})
target_include_directories(guiDryRun SYSTEM PRIVATE ${Boost_INCLUDE_DIRS})
target_include_directories(unitTests SYSTEM PRIVATE ${Boost_INCLUDE_DIRS})
target_link_libraries(unitTests PRIVATE ${Boost_UNIT_TEST_FRAMEWORK_LIBRARY})

################################################################################
# will use the FLTK libraries, so configure the project for it
# needs to have FLTK_DIR as an environment variable pointing to the dir where
# the library has been installed
# notes:
# - CMake's findFltk tool does not point on the installed version, so can't use it
# https://github.com/fltk/fltk
################################################################################
set(FLTK_SKIP_FORMS true)
set(FLTK_SKIP_FLUID true)
set(FLTK_SKIP_IMAGES true)
set(FLTK_SKIP_OPENGL true)
find_package(FLTK 1.4.5 REQUIRED)
# - FLTK cmake conf does not handle version :(
if(FLTK_VERSION VERSION_LESS "1.4.5")
  message(FATAL_ERROR "FLTK version '${FLTK_VERSION}' is too old, should be at least 1.4.5")
endif()
# Mark FLTK headers as SYSTEM to suppress warnings from external code
target_include_directories(mainLib SYSTEM PRIVATE ${FLTK_INCLUDE_DIRS})
target_link_libraries(mainLib PRIVATE ${FLTK_LIBRARIES})

################################################################################
# will use the frozen library, so configure the project for it
# needs to have frozen_DIR as an environment variable pointing to the dir where
# the library has been installed
# https://github.com/serge-sans-paille/frozen
################################################################################
# the version exported by the 1.2.0 lib is erroneously 1.1.0 so use it anyway
find_package(frozen 1.1.0 REQUIRED)
target_link_libraries(mainLib PRIVATE frozen::frozen-headers)
target_link_libraries(unitTests PRIVATE frozen::frozen-headers)

################################################################################
# will use the GSL library, so configure the project for it
# needs to have Microsoft.GSL_DIR as an environment variable pointing to the dir
# where the library has been installed
# https://github.com/microsoft/GSL
################################################################################
find_package(Microsoft.GSL CONFIG)
target_link_libraries(mainLib PRIVATE Microsoft.GSL::GSL)
target_link_libraries(phud PRIVATE Microsoft.GSL::GSL)
target_link_libraries(unitTests PRIVATE Microsoft.GSL::GSL)

################################################################################
# will use the SQLite library, so configure the project for it
# no way to specify the project version :(
# needs to have SQLite3_DIR as an environment variable pointing to the dir where
# the file Sqlite3Config.cmake has been generated
# the CONFIG is used to comply the website explanations
# https://github.com/azadkuh/sqlite-amalgamation
################################################################################
find_package(SQLite3 REQUIRED CONFIG) # see https://github.com/rhuijben/sqlite-amalgamation/issues/8 for getting the version
target_link_libraries(mainLib PRIVATE SQLite::sqlite3-static)
target_link_libraries(unitTests PRIVATE SQLite::sqlite3-static)
# the sqlite3 cmake package forgets that SQLite uses UuidCreate() from Rpcrt4 under Windows
target_link_libraries(mainLib PUBLIC $<$<PLATFORM_ID:Windows>:Rpcrt4>)

################################################################################
# On windows 11, we'll use the DwmSetWindowAttribute function to change the
# title bars color. This method is provided by the dwmapi library, so use it
################################################################################
if(WIN32)
    target_link_libraries(mainLib PRIVATE dwmapi)
    target_link_libraries(unitTests PRIVATE dwmapi)
endif()

################################################################################
# will use the spdlog library, so configure the project for it
# needs to have Spdlog_DIR as an environment variable pointing to the dir where
# the library has been installed.
# Note: we'll use fmt from this lib.
# https://github.com/gabime/spdlog
################################################################################
# Force spdlog to use static runtime library
set(SPDLOG_USE_STD_FORMAT OFF)
set(SPDLOG_FMT_EXTERNAL OFF)
find_package(spdlog 1.15.3 REQUIRED)
target_link_libraries(dbgen PRIVATE spdlog::spdlog)
target_link_libraries(guiDryRun PRIVATE spdlog::spdlog)
target_link_libraries(mainLib PRIVATE spdlog::spdlog)
target_link_libraries(phud PRIVATE spdlog::spdlog)
target_link_libraries(unitTests PRIVATE spdlog::spdlog)

################################################################################
# will use the EFSW (Entropia File System Watcher) library, so configure the
# project for it
# needs to have EFSW_DIR as an environment variable pointing to the dir where
# the library has been installed
# https://github.com/SpartanJ/efsw
################################################################################
find_package(efsw REQUIRED CONFIG)
target_link_libraries(mainLib PRIVATE efsw::efsw)
target_link_libraries(unitTests PRIVATE efsw::efsw)

################################################################################
# will use the stlab library, so configure the project for it
# needs to have stlab_DIR as an environment variable pointing to the dir where
# the stlab 'libraries' library has been installed
# https://github.com/stlab/libraries
################################################################################
find_package(stlab REQUIRED)
target_link_libraries(dbgen PRIVATE stlab::stlab)
target_link_libraries(mainLib PRIVATE stlab::stlab)
target_link_libraries(unitTests PRIVATE stlab::stlab)

################################################################################
# will use the utf8cpp library, which is a copy and paste header-only library.
# it should be in src/main/cpp/thirdParties/utfcpp
# https://github.com/nemtrif/utfcpp
################################################################################

################################################################################
# if used with Microsoft Visual Studio, link statically, compile with max
# warnings, compile with multiple threads (i.e. faster), use utf-8 without byte
# order mark, use phud as startup project, use the incremental build.
# see https://github.com/cpp-best-practices/cppbestpractices/blob/master/02-Use_the_Tools_Available.md
################################################################################
if(MSVC)
  # dbgen writes to console
  target_link_options(dbgen PRIVATE /DEBUG /SUBSYSTEM:CONSOLE)
  # set phud as the Visual Studio startup project
  set_property(DIRECTORY PROPERTY VS_STARTUP_PROJECT phud)
  # Security hardening for all executables.
  # Note: add_link_options() would only apply to the targets created after it, i.e. none here
  foreach(target_name IN ITEMS phud dbgen guiDryRun unitTests)
    target_link_options(${target_name} PRIVATE
                        /GUARD:CF # Control Flow Guard
                        /NXCOMPAT # Data Execution Prevention (DEP)
                        /DYNAMICBASE # Address Space Layout Randomization (ASLR)
                        # /GUARD:EHCONT would require all the libraries to be compiled with /guard:ehcont
                        /CETCOMPAT) # CET shadow stack: protects the return addresses
    # High entropy ASLR for 64-bit
    if(CMAKE_SIZEOF_VOID_P EQUAL 8)
      target_link_options(${target_name} PRIVATE /HIGHENTROPYVA)
    endif()
  endforeach()
  # /fsanitize=address, /fsanitize=undefined, /fsanitize=memory, /fsanitize=thread, /fsanitize=leak, /fsanitize=hwaddress
  #set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} /utf-8 /MP /ZI /Gy /EHsc /Zc:__cplusplus /fsanitize=leak" CACHE STRING "" FORCE)
  #set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} /ignore:4099" CACHE STRING "" FORCE)
  # target_compile_options(mainLib PRIVATE -fsanitize=address,undefined)
  # target_compile_options(phud PRIVATE -fsanitize=address,undefined)
  # target_compile_options(dbgen PRIVATE -fsanitize=address,undefined)
  # target_compile_options(guiDryRun PRIVATE -fsanitize=address,undefined)
  # target_compile_options(unitTests PRIVATE -fsanitize=address,undefined)
  #target_compile_options(${target_name} PRIVATE -fno-sanitize=signed-integer-overflow)
  # STL hardening - enhanced runtime checks (like operator[])
  target_compile_definitions(mainLib PRIVATE _MSVC_STL_HARDENING=1)
  target_compile_definitions(phud PRIVATE _MSVC_STL_HARDENING=1)
  target_compile_definitions(dbgen PRIVATE _MSVC_STL_HARDENING=1)
  target_compile_definitions(guiDryRun PRIVATE _MSVC_STL_HARDENING=1)
  target_compile_definitions(unitTests PRIVATE _MSVC_STL_HARDENING=1)

  # Additional security definitions
  # Disable insecure CRT functions warnings (use secure alternatives)
  target_compile_definitions(mainLib PRIVATE _CRT_SECURE_CPP_OVERLOAD_STANDARD_NAMES=1)
  target_compile_definitions(mainLib PRIVATE _CRT_SECURE_CPP_OVERLOAD_STANDARD_NAMES_COUNT=1)
################################################################################
# if used with MinGW, link statically, compile with max warnings, do not show
# the console window for phud.exe, use the Windows API, the thread API
# Note: if using https://gcc-mcf.lhmouse.com/, the executable must be deployed
# aside of the mcfgthread DLL, because it can't be statically linked. See 
# https://sourceforge.net/p/mingw-w64/mailman/mingw-w64-public/thread/575d13dd.430ac20a.33013.1aa0@mx.google.com/
################################################################################
else()
  target_link_libraries(mainLib PRIVATE "-lpsapi -pthread")
  #target_link_libraries(phud PRIVATE -mwindows)
  add_definitions(-DWIN32)
endif(MSVC)
