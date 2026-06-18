import { create } from "zustand";

import performences from "../img/performances.svg";
import interior from "../img/interior.svg";
import exterior from "../img/exterior.svg";
import colors from "../img/colors.svg";
import wheels from "../img/wheels.svg";
import extra from "../img/extra.svg";

const SideBarStore = create((set, get) => ({
    options: [
        { id: 1, label: "Performances", icon: performences },
        { id: 2, label: "Intérieur", icon: interior },
        { id: 3, label: "Extérieur", icon: exterior },
        { id: 4, label: "Couleurs", icon: colors },
        { id: 5, label: "Roues", icon: wheels },
        { id: 6, label: "Extras", icon: extra },
    ],
    selectedIndex: 1,
    DoorsOpened: false,
    setDoorsOpened: (value) => set({ DoorsOpened: value }),
    logo: true,

    currentBalance: 0
}));

export default SideBarStore;