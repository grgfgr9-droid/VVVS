import wheel from "../../../store/wheel";
import SideBarStore from "../../../store/SideBar";
import { useState, useEffect } from "react";
import PriceStore from "../../../store/price";

function WheelPeinture() {
  const { Colors } = wheel();
  const {} = SideBarStore();

  const [defaultValues, setDefaultValues] = useState({
    colorId: ""
  });

  useEffect(() => {
    setDefaultValues({
      colorId: wheel.getState().Colors.ColorSelected
    });
  }, []);

  const setColor = (color, type) => {
    const prixModification = PriceStore.getState().priceAll;
    const currentPrice = SideBarStore.getState().currentBalance;
    const appliedPrice = wheel.getState().Colors.colorPrice || 0;

    if (color.id === defaultValues.colorId) {
      if (appliedPrice > 0) {
        SideBarStore.setState(() => ({
          currentBalance: currentPrice - appliedPrice
        }));
      }
      
      wheel.setState((state) => ({
        Colors: {
          ...state.Colors,
          colorPrice: 0
        }
      }));
    }
    else if (appliedPrice === 0) {
      SideBarStore.setState(() => ({
        currentBalance: currentPrice + prixModification
      }));
      
      wheel.setState((state) => ({
        Colors: {
          ...state.Colors,
          colorPrice: prixModification
        }
      }));
    }

    wheel.setState((state) => ({
      Colors: {
        ...state.Colors,
        ColorSelected: color.id,
      },
    }));

    if(window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/setColor", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          type: type,
          color: color.color,
        }),
      });
    }
  };

  return (
    <>
      <div className="color-picker">
        {Colors.Colors.map((color) => (
          <div
            key={color.id}
            className={`color-picker__color ${
              wheel.getState().Colors.ColorSelected === color.id
                ? "selected"
                : ""
            }`}
            style={{ backgroundColor: color.color }}
            onClick={() => {
              setColor(color, "WheelColor");
            }}
          ></div>
        ))}
      </div>
    </>
  );
}

export default WheelPeinture;