import { create } from "zustand";

const InteriorStructureStore = create((set) => ({
  rollcageValue: -1,
  rollcageMaxValue: 0,
  setRollcageValue: (value) => set({ rollcageValue: value }),
  setRollcageMaxValue: (value) => set({ rollcageMaxValue: value }),
}));

export default InteriorStructureStore;