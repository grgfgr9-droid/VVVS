import NeonStore from "../../../store/Neons";
import GraphiqueColor from "./GraphiqueColor";
import SideBarStore from "../../../store/SideBar";
import { useState, useEffect } from "react";
import PriceStore from "../../../store/price";

function Neons() {
  const { colors } = NeonStore();
  const {} = SideBarStore();

  const [defaultValues, setDefaultValues] = useState({
    pos1: false,
    pos2: false,
    pos3: false,
    pos4: false
  });

  useEffect(() => {
    setDefaultValues({
      pos1: NeonStore.getState().check.pos1,
      pos2: NeonStore.getState().check.pos2,
      pos3: NeonStore.getState().check.pos3,
      pos4: NeonStore.getState().check.pos4
    });
  }, []);

  const neons = (position) => {
    const prixModification = PriceStore.getState().priceAll;
    const currentPrice = SideBarStore.getState().currentBalance;
    const appliedPrice = NeonStore.getState().check[`${position}Price`] || 0;

    const newState = !NeonStore.getState().check[position];

    if (newState === defaultValues[position]) {
      if (appliedPrice > 0) {
        SideBarStore.setState(() => ({
          currentBalance: currentPrice - appliedPrice
        }));
      }
      
      NeonStore.setState((state) => ({
        check: {
          ...state.check,
          [`${position}Price`]: 0
        }
      }));
    }
    else if (appliedPrice === 0) {
      SideBarStore.setState(() => ({
        currentBalance: currentPrice + prixModification
      }));
      
      NeonStore.setState((state) => ({
        check: {
          ...state.check,
          [`${position}Price`]: prixModification
        }
      }));
    }

    NeonStore.setState((state) => ({
      check: {
        ...state.check,
        [position]: !state.check[position],
      },
    }));

    if (window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/setColor", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          type: "NeonsPos",
          position: position,
          state: NeonStore.getState().check[position],
        }),
      });
    }
  };

  const changeColor = (type, color) => {
    NeonStore.setState((state) => ({
      Colors: {
        ...state.Colors,
        [type]: color.id,
      },
    }));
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
  };

  return (
    <>
      <div>
        <input
          type="checkbox"
          checked={NeonStore.getState().check.pos1}
          onChange={() => {
            neons("pos1");
          }}
        />
        <input
          type="checkbox"
          checked={NeonStore.getState().check.pos2}
          onChange={() => {
            neons("pos2");
          }}
        />{" "}
        <input
          type="checkbox"
          checked={NeonStore.getState().check.pos3}
          onChange={() => {
            neons("pos3");
          }}
        />{" "}
        <input
          type="checkbox"
          checked={NeonStore.getState().check.pos4}
          onChange={() => {
            neons("pos4");
          }}
        />
        <GraphiqueColor
          onColorChange={(d) => {
            const color = {
              id: `custom-${d.r}-${d.g}-${d.b}`,
              color: `rgb(${d.r}, ${d.g}, ${d.b})`,
            };
            changeColor("NeonsColor", color);
          }}
        />
        <div
          class="flexbox-fix"
          style={{
            margin: "0px -10px",
            padding: "10px 0px 0px 10px",
            borderTop: "1px solid rgb(238, 238, 238)",
            display: "flex",
            flexWrap: "wrap",
            position: "relative",
          }}
        >
          {colors.map((color) => (
            <div
              key={color.title}
              style={{
                width: "16px",
                height: "16px",
                margin: "0px 10px 10px 0px",
              }}
            >
              <span>
                <div
                  title={color.title}
                  tabindex="0"
                  style={{
                    background: `${color.rgb}`,
                    height: "100%",
                    width: "100%",
                    cursor: "pointer",
                    position: "relative",
                    outline: "none",
                    borderRadius: "3px",
                    boxShadow: "rgba(0, 0, 0, 0.15) 0px 0px 0px 1px inset",
                  }}
                  onClick={() => {
                    color.color = color.rgb;
                    changeColor("NeonsColor", color);
                  }}
                ></div>
              </span>
            </div>
          ))}
        </div>
      </div>
    </>
  );
}

export default Neons;
