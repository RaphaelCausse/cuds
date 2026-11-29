/******************************************************************************
 * \file export.h
 * \package cuds
 * \author Raphael CAUSSE (raphael.causse2@gmail.com)
 * \brief Declarations for symbols visibility of CUDS library.
 *****************************************************************************/

#ifndef CUDS_EXPORT_H
#define CUDS_EXPORT_H

/*****************************************************************************/
/* LANGUAGE STANDARD */
/*****************************************************************************/

#if defined(__STDC_VERSION__) && (__STDC_VERSION__ < 199901L)
#error "CUDS requires at least C99."
#endif /* __STDC_VERISON__ */

/*****************************************************************************/
/* SYMBOL VISIBILITY */
/*****************************************************************************/

/**
 * Marks a symbol as part of the public ABI of the shared library.
 */
#if defined(_CUDS_SHARED)
#if defined(_WIN32) || defined(_WIN64) || defined(__CYGWIN__)
#if defined(_CUDS_SHARED_EXPORT)
/** 
 * \brief Exporting symbols of shared library.
 */
#define CUDS_API __declspec(dllexport)
#else
/**
 * \brief Importing symbols of shared library.
 */
#define CUDS_API __declspec(dllimport)
#endif /* _CUDS_SHARED_EXPORT */

#elif defined(__GNUC__) || defined(__clang__)
/**
 * \brief Shared library symbols visibility.
 */
#define CUDS_API __attribute__((visibility("default")))
#else
#define CUDS_API
#endif /*_WIN32 */

#else
#define CUDS_API
#endif /* _CUDS_SHARED */

/*****************************************************************************/
/* C++ LINKAGE */
/*****************************************************************************/

/**
 * Wrap public declarations so the library is usable from C++.
 */
#ifdef __cplusplus
#define CUDS_EXTERN_C_BEGIN extern "C" {
#define CUDS_EXTERN_C_END }
#else
#define CUDS_EXTERN_C_BEGIN
#define CUDS_EXTERN_C_END
#endif /* __cplusplus */

#endif /* CUDS_EXPORT_H */
