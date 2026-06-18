import { create } from "zustand";

const usePerformanceStore = create((set, get) => ({
  moteurValue: -1,
  freinsValue: -1,
  transmissionValue:2,
  suspensionValue: -1,
  turboChecked: false,

  moteurMaxValue: 3,
  freinsMaxValue: 3,
  transmissionMaxValue: 3,
  suspensionMaxValue: 3,

  setMoteurValue: (value) => set({ moteurValue: value }),
  setFreinsValue: (value) => set({ freinsValue: value }),
  setTransmissionValue: (value) => set({ transmissionValue: value }),
  setSuspensionValue: (value) => set({ suspensionValue: value }),
  setTurboChecked: (checked) => set({ turboChecked: checked }),

  setMoteurMaxValue: (value) => set({ moteurMaxValue: value }),
  setFreinsMaxValue: (value) => set({ freinsMaxValue: value }),
  setTransmissionMaxValue: (value) => set({ transmissionMaxValue: value }),
  setSuspensionMaxValue: (value) => set({ suspensionMaxValue: value }),

  incrementMoteur: () => {
    const currentValue = get().moteurValue;
    if (currentValue < get().moteurMaxValue) {
      set({ moteurValue: currentValue + 1 });
      fetchUI("engine", currentValue + 1)
    }
  },

  decrementMoteur: () => {
    const currentValue = get().moteurValue;
    if (currentValue > -1) {
      set({ moteurValue: currentValue - 1 });
      fetchUI("engine", currentValue - 1)
    }
  },

  incrementFreins: () => {
    const currentValue = get().freinsValue;
    if (currentValue < get().freinsMaxValue) {
      set({ freinsValue: currentValue + 1 });
      fetchUI("breaks", currentValue + 1)
    }
  },

  decrementFreins: () => {
    const currentValue = get().freinsValue;
    if (currentValue > -1) {
      set({ freinsValue: currentValue - 1 });
      fetchUI("breaks", currentValue - 1)
    }
  },

  incrementTransmission: () => {
    const currentValue = get().transmissionValue;
    if (currentValue < get().transmissionMaxValue) {
      set({ transmissionValue: currentValue + 1 });
      fetchUI("transmission", currentValue + 1)
    }
  },

  decrementTransmission: () => {
    const currentValue = get().transmissionValue;
    if (currentValue > -1) {
      set({ transmissionValue: currentValue - 1 });
      fetchUI("transmission", currentValue - 1)
    }
  },

  incrementSuspension: () => {
    const currentValue = get().suspensionValue;
    if (currentValue < get().suspensionMaxValue) {
      set({ suspensionValue: currentValue + 1 });
      fetchUI("suspension", currentValue + 1)
    }
  },

  decrementSuspension: () => {
    const currentValue = get().suspensionValue;
    if (currentValue > -1) {
      set({ suspensionValue: currentValue - 1 });
      fetchUI("suspension", currentValue - 1)
    }
  },

  resetValues: () =>
    set({
      moteurValue: -1,
      freinsValue: -1,
      transmissionValue: -1,
      suspensionValue: -1,
      turboChecked: false,
    }),

  getTotalLevel: () => {
    const {
      moteurValue,
      freinsValue,
      transmissionValue,
      suspensionValue,
      turboChecked,
    } = get();
    const turboBonus = turboChecked ? 2 : 0;
    return (
      moteurValue +
      1 +
      (freinsValue + 1) +
      (transmissionValue + 1) +
      (suspensionValue + 1) +
      turboBonus
    );
  },
}));

function fetchUI(type, count) {
  fetch("https://" + GetParentResourceName() + "/setCustom", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      type: type,
      level: count,
    }),
  });
}

export default usePerformanceStore;
