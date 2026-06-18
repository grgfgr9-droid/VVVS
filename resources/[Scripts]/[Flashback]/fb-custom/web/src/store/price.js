import { create } from "zustand";

const PriceStore = create((set, get) => ({
    pricePerfomances: 0,
    priceAll: 0,
    setPricePerfomances: (value) => set({ pricePerfomances: value }),
    setPriceAll: (value) => set({ priceAll: value })
}));

export default PriceStore;