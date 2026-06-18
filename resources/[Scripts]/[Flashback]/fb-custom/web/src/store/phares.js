import { create } from "zustand";

const PharesStores = create((set, get) => ({
    customPhares: false,
}));

export default PharesStores;