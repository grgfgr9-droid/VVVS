import { create } from "zustand";

const StructureStore = create((set, get) => ({
  moteurValue: -1,
  freinsValue: -1,
  transmissionValue: -1,
  suspensionValue: -1,
  turboChecked: false,
  

  setMoteurValue: (value) => set({ moteurValue: value }),
  setFreinsValue: (value) => set({ freinsValue: value }),
  setTransmissionValue: (value) => set({ transmissionValue: value }),
  setSuspensionValue: (value) => set({ suspensionValue: value }),
  setTurboChecked: (checked) => set({ turboChecked: checked }),
  

  incrementMoteur: () => {
    const currentValue = get().moteurValue;
    if (currentValue < 3) {
      set({ moteurValue: currentValue + 1 });
    }
  },
  
  decrementMoteur: () => {
    const currentValue = get().moteurValue;
    if (currentValue > -1) {
      set({ moteurValue: currentValue - 1 });
    }
  },
  
  incrementFreins: () => {
    const currentValue = get().freinsValue;
    if (currentValue < 2) {
      set({ freinsValue: currentValue + 1 });
    }
  },
  
  decrementFreins: () => {
    const currentValue = get().freinsValue;
    if (currentValue > -1) {
      set({ freinsValue: currentValue - 1 });
    }
  },
  
  incrementTransmission: () => {
    const currentValue = get().transmissionValue;
    if (currentValue < 2) {
      set({ transmissionValue: currentValue + 1 });
    }
  },
  
  decrementTransmission: () => {
    const currentValue = get().transmissionValue;
    if (currentValue > -1) {
      set({ transmissionValue: currentValue - 1 });
    }
  },
  
  incrementSuspension: () => {
    const currentValue = get().suspensionValue;
    if (currentValue < 3) {
      set({ suspensionValue: currentValue + 1 });
    }
  },
  
  decrementSuspension: () => {
    const currentValue = get().suspensionValue;
    if (currentValue > -1) {
      set({ suspensionValue: currentValue - 1 });
    }
  },
  
  resetValues: () => set({
    moteurValue: -1,
    freinsValue: -1,
    transmissionValue: -1,
    suspensionValue: -1,
    turboChecked: false
  }),
  
  getTotalLevel: () => {
    const { moteurValue, freinsValue, transmissionValue, suspensionValue, turboChecked } = get();
    const turboBonus = turboChecked ? 2 : 0;
    return (moteurValue + 1) + (freinsValue + 1) + (transmissionValue + 1) + (suspensionValue + 1) + turboBonus;
  }
}));

export default StructureStore;