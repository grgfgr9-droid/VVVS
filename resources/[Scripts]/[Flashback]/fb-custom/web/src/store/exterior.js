import { create } from "zustand";

import structure from "../img/structure.svg";
import capot from "../img/capot.svg";
import carbody from "../img/corpsVeh.svg";
import plate from "../img/plate.svg";

const ExteriorStore = create((set, get) => ({
  options: [
    { id: 1, label: "Avant", icon: structure },
    { id: 2, label: "Capot", icon: capot },
    { id: 3, label: "Habillage", icon: carbody },
    { id: 4, label: "Plaque", icon: plate },
  ],

  selectedIndex: 1,

  front: {
    roofValue: -1,
    PotValue: -1,
    spoilerValue: -1,

    roofMaxValue: 10,
    PotMaxValue: 10,
    spoilerMaxValue: 10,
  },

  capot: {
    capotValue: -1,
    hornValue: -1,

    capotMaxValue: 9,
    hornMaxValue: 57,
  },

  habillage: {
    frontBumperValue: -1,
    backBumperValue: -1,
    BasCaisseValue: -1,

    frontBumperMaxValue: 20,
    backBumperMaxValue: 22,
    BasCaisseMaxValue: 21,
  },

  plaque: {
    plaqueValue: 0,
    plaqueMaxValue: 10,
  },
}));

export default ExteriorStore;
