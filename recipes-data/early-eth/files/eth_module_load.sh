#!/bin/sh
# Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
# SPDX-License-Identifier: BSD-3-Clause-Clear

modprobe ipv6
modprobe phylink
modprobe marvell
modprobe aquantia
modprobe phy_qcom_sgmii_eth
modprobe phy-qcom-sgmii-eth-scmi
modprobe pcs_xpcs
modprobe pcs-xpcs-qcom-auto
modprobe stmmac
modprobe stmmac_platform
modprobe dwmac_qcom_ethqos
