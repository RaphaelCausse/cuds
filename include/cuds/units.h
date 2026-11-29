/******************************************************************************
 * \file units.h
 * \package cuds
 * \author Raphael CAUSSE (raphael.causse2@gmail.com)
 * \brief Declarations for units handleling of CUDS library.
 *****************************************************************************/

#ifndef CUDS_UNITS_H
#define CUDS_UNITS_H

/*****************************************************************************/
/* INCLUDES */
/*****************************************************************************/

#include <stddef.h>

/*****************************************************************************/
/* MACROS: DATA SIZE */
/*****************************************************************************/

/**
 * \brief Convert a value expressed in kilobytes to bytes.
 * \param[in] n Number of kilobytes.
 * \return The equivalent number of bytes (size_t).
 * \note Uses decimal units (1 KB = 1000 bytes).
 */
#define CUDS_KB(n) ((size_t)(n) * (size_t)1000)

/**
 * \brief Convert a value expressed in megabytes to bytes.
 * \param[in] n Number of megabytes.
 * \return The equivalent number of bytes (size_t).
 * \note Uses decimal units (1 MB = 1000^2 bytes).
 */
#define CUDS_MB(n) (CUDS_KB(n) * (size_t)1000)

/**
 * \brief Convert a value expressed in gigabytes to bytes.
 * \param[in] n Number of gigabytes.
 * \return The equivalent number of bytes (size_t).
 * \note Uses decimal units (1 GB = 1000^3 bytes).
 */
#define CUDS_GB(n) (CUDS_MB(n) * (size_t)1000)

/**
 * \brief Convert a value expressed in kibibytes to bytes.
 * \param[in] n Number of kibibytes.
 * \return The equivalent number of bytes (size_t).
 * \note Uses binary units (1 KiB = 1024 bytes).
 */
#define CUDS_KIB(n) ((size_t)(n) * (size_t)1024)

/**
 * \brief Convert a value expressed in mebibytes to bytes.
 * \param[in] n Number of mebibytes.
 * \return The equivalent number of bytes (size_t).
 * \note Uses binary units (1 MiB = 1024^2 bytes).
 */
#define CUDS_MIB(n) (CUDS_KIB(n) * (size_t)1024)

/**
 * \brief Convert a value expressed in gibibytes to bytes.
 * \param[in] n Number of gibibytes.
 * \return The equivalent number of bytes (size_t).
 * \note Uses binary units (1 GiB = 1024^3 bytes).
 */
#define CUDS_GIB(n) (CUDS_MIB(n) * (size_t)1024)

#endif /* CUDS_UNITS_H */