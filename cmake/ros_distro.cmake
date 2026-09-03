# --- ROS 2 Distro Detection and Target Preprocessor Definitions -----------------
#
# Detects the current ROS 2 distribution and adds preprocessor definitions
# to a parameterized target (e.g., ROS_DISTRO_HUMBLE, ROS_DISTRO_JAZZY, ROS_DISTRO_LYRICAL).
#
# Usage:
#   detect_ros_distro(<target> [PUBLIC | PRIVATE | INTERFACE])
#   add_ros_distro_definition(<target> [PUBLIC | PRIVATE | INTERFACE])
#   target_ros_distro_definition(<target> [PUBLIC | PRIVATE | INTERFACE])
#
# :param target: the target name
# :type target: string
# :param scope: optional scope keyword (PUBLIC, PRIVATE, INTERFACE). Default: PUBLIC.
#
function(detect_ros_distro target)
  if(NOT TARGET "${target}")
    message(FATAL_ERROR "detect_ros_distro(): '${target}' is not a valid CMake target.")
  endif()

  cmake_parse_arguments(ARG "PUBLIC;PRIVATE;INTERFACE" "" "" ${ARGN})

  set(SCOPE_KEYWORD "PUBLIC")
  if(ARG_INTERFACE)
    set(SCOPE_KEYWORD "INTERFACE")
  elseif(ARG_PRIVATE)
    set(SCOPE_KEYWORD "PRIVATE")
  elseif(ARG_PUBLIC)
    set(SCOPE_KEYWORD "PUBLIC")
  endif()

  # 1. Detect ROS 2 distribution from CMake variable, environment, or prefix paths
  set(DETECTED_DISTRO "")
  if(DEFINED ROS_DISTRO AND NOT "${ROS_DISTRO}" STREQUAL "")
    set(DETECTED_DISTRO "${ROS_DISTRO}")
  elseif(DEFINED ENV{ROS_DISTRO} AND NOT "$ENV{ROS_DISTRO}" STREQUAL "")
    set(DETECTED_DISTRO "$ENV{ROS_DISTRO}")
  else()
    # Fallback heuristic: check CMAKE_PREFIX_PATH or AMENT_PREFIX_PATH for /opt/ros/<distro>
    foreach(_prefix IN LISTS CMAKE_PREFIX_PATH AMENT_PREFIX_PATH ENV{AMENT_PREFIX_PATH} ENV{CMAKE_PREFIX_PATH})
      if(_prefix MATCHES "/opt/ros/([^/]+)")
        set(DETECTED_DISTRO "${CMAKE_MATCH_1}")
        break()
      endif()
    endforeach()
  endif()

  if("${DETECTED_DISTRO}" STREQUAL "")
    message(WARNING "detect_ros_distro(): Unable to detect ROS 2 distribution from environment or prefix paths.")
    return()
  endif()

  # Normalize distro name
  string(TOUPPER "${DETECTED_DISTRO}" DISTRO_UPPER)
  string(TOLOWER "${DETECTED_DISTRO}" DISTRO_LOWER)

  # Add preprocessor definitions to the target
  target_compile_definitions("${target}" ${SCOPE_KEYWORD}
    "ROS_DISTRO_${DISTRO_UPPER}"
    "ROS_DISTRO_${DISTRO_UPPER}=1"
    "ROS_DISTRO=\"${DISTRO_LOWER}\""
    "ROS_DISTRO_STRING=\"${DISTRO_LOWER}\""
  )

  message(STATUS "Configured target '${target}' for ROS 2 distro '${DISTRO_LOWER}' (definition: ROS_DISTRO_${DISTRO_UPPER})")
endfunction()

# Aliases for convenience and consistent naming conventions
function(add_ros_distro_definition target)
  detect_ros_distro(${target} ${ARGN})
endfunction()

function(target_ros_distro_definition target)
  detect_ros_distro(${target} ${ARGN})
endfunction()

function(csm_detect_ros_distro target)
  detect_ros_distro(${target} ${ARGN})
endfunction()
