/*
 * SPDX-FileCopyrightText: 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */

/*
 * Minimal nl80211 driver command library for mainline ath10k (QCA9377).
 *
 * Without BOARD_WPA_SUPPLICANT_PRIVATE_LIB, AOSP compiles wpa_supplicant with
 * -DANDROID_LIB_STUB, leaving .driver_cmd = NULL. ISupplicantStaIface.setCountryCode()
 * then always fails with FAILURE_UNKNOWN, preventing WifiCountryCode from ever
 * updating mDriverCountryCode and causing BaseSoftApTracker to clear 5 GHz
 * SoftAP capabilities ("5 GHz band is not available in your country or region").
 */

#include "includes.h"

#include <ctype.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <netinet/in.h>
#include <linux/if.h>

#include "common.h"
#include "driver.h"
#include "driver_nl80211.h"
#include "android_drv.h"
#include "linux_ioctl.h"

int wpa_driver_nl80211_driver_cmd(void *priv, char *cmd, char *buf,
                                  size_t buf_len) {
    struct i802_bss *bss = priv;
    struct wpa_driver_nl80211_data *drv = bss ? bss->drv : NULL;
    int ret = 0;

    if (!drv || !cmd) {
        return -1;
    }

    if (os_strcasecmp(cmd, "STOP") == 0) {
        linux_set_iface_flags(drv->global->ioctl_sock, bss->ifname, 0);
        wpa_msg(drv->ctx, MSG_INFO, WPA_EVENT_DRIVER_STATE "STOPPED");
    } else if (os_strcasecmp(cmd, "START") == 0) {
        linux_set_iface_flags(drv->global->ioctl_sock, bss->ifname, 1);
        wpa_msg(drv->ctx, MSG_INFO, WPA_EVENT_DRIVER_STATE "STARTED");
    } else if (os_strcasecmp(cmd, "MACADDR") == 0) {
        u8 macaddr[ETH_ALEN] = {};
        ret = linux_get_ifhwaddr(drv->global->ioctl_sock, bss->ifname, macaddr);
        if (!ret) {
            ret = os_snprintf(buf, buf_len, "Macaddr = " MACSTR "\n",
                              MAC2STR(macaddr));
        }
    } else if (os_strcasecmp(cmd, "RELOAD") == 0) {
        wpa_msg(drv->ctx, MSG_INFO, WPA_EVENT_DRIVER_STATE "HANGED");
    } else if (os_strncasecmp(cmd, "COUNTRY ", 8) == 0 && os_strlen(cmd) >= 10) {
        char alpha2[3] = {
            (char)toupper((unsigned char)cmd[8]),
            (char)toupper((unsigned char)cmd[9]),
            '\0',
        };
        if (wpa_driver_nl80211_ops.set_country) {
            ret = wpa_driver_nl80211_ops.set_country(priv, alpha2);
            wpa_printf(MSG_INFO, "nl80211: driver_cmd COUNTRY %s -> %d",
                       alpha2, ret);
        }
    } else {
        /* Acknowledge optional vendor-specific commands cleanly. */
        ret = 0;
    }

    return ret;
}

int wpa_driver_set_p2p_noa(void *priv, u8 count, int start, int duration) {
    return 0;
}

int wpa_driver_get_p2p_noa(void *priv, u8 *buf, size_t len) {
    return 0;
}

int wpa_driver_set_p2p_ps(void *priv, int legacy_ps, int opp_ps, int ctwindow) {
    return -1;
}

int wpa_driver_set_ap_wps_p2p_ie(void *priv, const struct wpabuf *beacon,
                                 const struct wpabuf *proberesp,
                                 const struct wpabuf *assocresp) {
    return 0;
}
