import PharesStores from "../../../store/phares";
import GraphiqueColor from "./GraphiqueColor";
import SideBarStore from "../../../store/SideBar";
import { useState, useEffect } from "react";
import PriceStore from "../../../store/price";

function Phares() {
  const {} = PharesStores();
  const {} = SideBarStore();

  const [defaultValues, setDefaultValues] = useState({
    customPhares: false
  });

  useEffect(() => {
    setDefaultValues({
      customPhares: PharesStores.getState().customPhares
    });
  }, []);

  const changeColor = (type, color) => {
    const prixModification = PriceStore.getState().priceAll;
    const currentPrice = SideBarStore.getState().currentBalance;
    const appliedPrice = PharesStores.getState()[`${type}Price`] || 0;

    switch (type) {
      case "checkboxXenonLight":
        const newState = !PharesStores.getState().customPhares;

        if (newState === defaultValues.customPhares) {
          if (appliedPrice > 0) {
            SideBarStore.setState(() => ({
              currentBalance: currentPrice - appliedPrice
            }));
          }
          
          PharesStores.setState((state) => ({
            [`${type}Price`]: 0
          }));
        }
        else if (appliedPrice === 0) {
          SideBarStore.setState(() => ({
            currentBalance: currentPrice + prixModification
          }));
          
          PharesStores.setState((state) => ({
            [`${type}Price`]: prixModification
          }));
        }

        PharesStores.setState({
          customPhares: newState,
        });

        if (window.invokeNative) {
          fetch("https://" + GetParentResourceName() + "/setColor", {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
            },
            body: JSON.stringify({
              type: type,
              state: newState,
            }),
          });
        }
        break;

      case "XenonLightColor":
        if (window.invokeNative) {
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
        break;

      default:
        break;
    }
  };

  return (
    <>
      <div>
        <div>
          <div class="title">Phare xénons</div>
          <input
            type="checkbox"
            checked={PharesStores.getState().customPhares}
            onClick={() => {
              changeColor("checkboxXenonLight");
            }}
          />
        </div>
        {PharesStores.getState().customPhares && (
          <GraphiqueColor
            onColorChange={(d) => {
              const color = {
                id: `custom-${d.r}-${d.g}-${d.b}`,
                color: `rgb(${d.r}, ${d.g}, ${d.b})`,
              };
              changeColor("XenonLightColor", color);
            }}
          />
        )}
      </div>
    </>
  );
}

export default Phares;
