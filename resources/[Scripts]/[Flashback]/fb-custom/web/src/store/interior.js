import { create } from "zustand";

import interior from "../img/interior.svg";
import structure from "../img/structure.svg";

const InteriorStore = create((set, get) => ({
    options: [
        { id: 1, label: "Habitacle", icon: interior },
        { id: 2, label: "Structure", icon: structure },
    ],
    selectedIndex: 1,
}));

export default InteriorStore;