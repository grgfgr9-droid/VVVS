import { create } from "zustand";

const NeonStore = create((set, get) => ({
    colors: [
        {title: "#D0021B", rgb: "rgb(208, 2, 27)"},
        {title: "#F5A623", rgb: "rgb(245, 166, 35)"},
        {title: "#F8E71C", rgb: "rgb(248, 231, 28)"},
        {title: "#8B572A", rgb: "rgb(139, 87, 42)"},
        {title: "#7ED321", rgb: "rgb(126, 211, 33)"},
        {title: "#417505", rgb: "rgb(65, 117, 5)"},
        {title: "#BD10E0", rgb: "rgb(189, 16, 224)"},
        {title: "#9013FE", rgb: "rgb(144, 19, 254)"},
        {title: "#4A90E2", rgb: "rgb(74, 144, 226)"},
        {title: "#50E3C2", rgb: "rgb(80, 227, 194)"},
        {title: "#B8E986", rgb: "rgb(184, 233, 134)"},
        {title: "#000000", rgb: "rgb(0, 0, 0)"},
        {title: "#4A4A4A", rgb: "rgb(74, 74, 74)"},
        {title: "#9B9B9B", rgb: "rgb(155, 155, 155)"},
        {title: "#FFFFFF", rgb: "rgb(255, 255, 255)"}
    ],

    check: {
        pos1: false,
        pos2: false,
        pos3: false,
        pos4: false
    },

    WindowValue: -1,
    WindowMaxValue: 10,
}));

export default NeonStore;