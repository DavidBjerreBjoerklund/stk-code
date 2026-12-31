if("$ENV{TARGET_BUILD_DIR}" STREQUAL "" OR NOT "$ENV{WRAPPER_NAME}" MATCHES "[.]app$")
    message(FATAL_ERROR "Missing Xcode app destination")
endif()
file(COPY "${SOURCE_DIR}/" DESTINATION "$ENV{TARGET_BUILD_DIR}/$ENV{WRAPPER_NAME}/data"
     PATTERN ".git" EXCLUDE PATTERN ".svn" EXCLUDE)
