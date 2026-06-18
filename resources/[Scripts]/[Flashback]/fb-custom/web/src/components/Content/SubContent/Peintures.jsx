import GraphiqueColor from "./GraphiqueColor";
import SideBarStore from "../../../store/SideBar";
import { useState, useEffect } from "react";
import PriceStore from "../../../store/price";

function Peintures({ Groups, ColorStore, Colors1 }) {
  const {} = SideBarStore();

  const [defaultValues, setDefaultValues] = useState({
    principal: 0,
    secondary: 0,
    nacrage: 0
  });

  useEffect(() => {
    setDefaultValues({
      principal: ColorStore.getState().Colors.principal,
      secondary: ColorStore.getState().Colors.secondary, 
      nacrage: ColorStore.getState().Colors.nacrage
    });
  }, []);

  function setColor(color, type) {
    const prixModification = PriceStore.getState().priceAll;
    const currentPrice = SideBarStore.getState().currentBalance;
    const appliedPrice = ColorStore.getState().Colors[`${type}Price`] || 0;

    if (color.id === defaultValues[type]) {
      if (appliedPrice > 0) {
        SideBarStore.setState(() => ({
          currentBalance: currentPrice - appliedPrice
        }));
      }
      
      ColorStore.setState((state) => ({
        Colors: {
          ...state.Colors,
          [`${type}Price`]: 0
        }
      }));
    }
    else if (appliedPrice === 0) {
      SideBarStore.setState(() => ({
        currentBalance: currentPrice + prixModification
      }));
      
      ColorStore.setState((state) => ({
        Colors: {
          ...state.Colors,
          [`${type}Price`]: prixModification
        }
      }));
    }

    if (type === "principal") {
      ColorStore.setState((state) => ({
        Colors: {
          ...state.Colors,
          principal: color.id,
        },
      }));
    } else if (type === "secondary") {
      ColorStore.setState((state) => ({
        Colors: {
          ...state.Colors,
          secondary: color.id,
        },
      }));
    } else if (type === "nacrage") {
      ColorStore.setState((state) => ({
        Colors: {
          ...state.Colors,
          nacrage: color.id,
        },
      }));
    }

    if (window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/setColor", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          color: color.color,
          type: type,
        }),
      });
    }
  }

  return (
    <>
      <div>
        <div
          className={`color-grp ${Groups.group1 ? "open" : ""}`}
          onClick={() => {
            ColorStore.setState((state) => ({
              Groups: {
                ...state.Groups,
                group1: !state.Groups.group1,
              },
            }));
          }}
        >
          <div class={`title ${Groups.group1 ? "open" : ""}`}>
            Couleur primaire
            <svg
              stroke="currentColor"
              fill="currentColor"
              stroke-width="0"
              viewBox="0 0 512 512"
              height="1em"
              width="1em"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path d="M294.1 256L167 129c-9.4-9.4-9.4-24.6 0-33.9s24.6-9.3 34 0L345 239c9.1 9.1 9.3 23.7.7 33.1L201.1 417c-4.7 4.7-10.9 7-17 7s-12.3-2.3-17-7c-9.4-9.4-9.4-24.6 0-33.9l127-127.1z"></path>
            </svg>
          </div>
        </div>
        {Groups.group1 && (
          <div>
            <div class="color-choice">
              <button
                class={`simples ${
                  !ColorStore.getState().Colors.customColor1 ? "selected" : ""
                }`}
                onClick={() => {
                  ColorStore.setState((state) => ({
                    Colors: {
                      ...state.Colors,
                      customColor1: false,
                    },
                  }));
                }}
              >
                Couleurs simples
              </button>
              <button
                class={`personnalisées ${
                  ColorStore.getState().Colors.customColor1 ? "selected" : ""
                }`}
                onClick={() => {
                  ColorStore.setState((state) => ({
                    Colors: {
                      ...state.Colors,
                      customColor1: true,
                    },
                  }));
                }}
              >
                Couleurs personnalisées
              </button>
            </div>
            {!ColorStore.getState().Colors.customColor1 && (
              <div class="color-picker">
                {Colors1.map((color) => (
                  <div
                    key={color.id}
                    className={`color-picker__color ${
                      ColorStore.getState().Colors.principal === color.id
                        ? "selected"
                        : ""
                    }`}
                    style={{ backgroundColor: color.color }}
                    onClick={() => setColor(color, "principal")}
                  ></div>
                ))}
              </div>
            )}
            {ColorStore.getState().Colors.customColor1 && (
              <>
                <GraphiqueColor
                  onColorChange={(d) => {
                    const color = {
                      id: `custom-${d.r}-${d.g}-${d.b}`,
                      color: `rgb(${d.r}, ${d.g}, ${d.b})`,
                    };
                    setColor(color, "principal");
                  }}
                />
              </>
            )}
          </div>
        )}
        <div
          className={`color-grp ${Groups.group2 ? "open" : ""}`}
          onClick={() => {
            ColorStore.setState((state) => ({
              Groups: {
                ...state.Groups,
                group2: !state.Groups.group2,
              },
            }));
          }}
        >
          <div class={`title ${Groups.group2 ? "open" : ""}`}>
            Couleur secondaire
            <svg
              stroke="currentColor"
              fill="currentColor"
              stroke-width="0"
              viewBox="0 0 512 512"
              height="1em"
              width="1em"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path d="M294.1 256L167 129c-9.4-9.4-9.4-24.6 0-33.9s24.6-9.3 34 0L345 239c9.1 9.1 9.3 23.7.7 33.1L201.1 417c-4.7 4.7-10.9 7-17 7s-12.3-2.3-17-7c-9.4-9.4-9.4-24.6 0-33.9l127-127.1z"></path>
            </svg>
          </div>
        </div>
        {Groups.group2 && (
          <>
            <div class="color-choice">
              <button
                class={`simples ${
                  !ColorStore.getState().Colors.customColor2 ? "selected" : ""
                }`}
                onClick={() => {
                  ColorStore.setState((state) => ({
                    Colors: {
                      ...state.Colors,
                      customColor2: false,
                    },
                  }));
                }}
              >
                Couleurs simples
              </button>
              <button
                class={`personnalisées ${
                  ColorStore.getState().Colors.customColor2 ? "selected" : ""
                }`}
                onClick={() => {
                  ColorStore.setState((state) => ({
                    Colors: {
                      ...state.Colors,
                      customColor2: true,
                    },
                  }));
                }}
              >
                Couleurs personnalisées
              </button>
            </div>
            {!ColorStore.getState().Colors.customColor2 && (
              <div class="color-picker">
                {Colors1.map((color) => (
                  <div
                    key={color.id}
                    className={`color-picker__color ${
                      ColorStore.getState().Colors.secondary === color.id
                        ? "selected"
                        : ""
                    }`}
                    style={{ backgroundColor: color.color }}
                    onClick={() => setColor(color, "secondary")}
                  ></div>
                ))}
              </div>
            )}
            {ColorStore.getState().Colors.customColor2 && (
              <GraphiqueColor
                onColorChange={(d) => {
                  const color = {
                    id: `custom-${d.r}-${d.g}-${d.b}`,
                    color: `rgb(${d.r}, ${d.g}, ${d.b})`,
                  };
                  setColor(color, "secondary");
                }}
              />
            )}
          </>
        )}
        <div
          class={`color-grp ${Groups.group3 ? "open" : ""}`}
          onClick={() => {
            ColorStore.setState((state) => ({
              Groups: {
                ...state.Groups,
                group3: !state.Groups.group3,
              },
            }));
          }}
        >
          <div class={`title ${Groups.group3 ? "open" : ""}`}>
            Nacrage
            <svg
              stroke="currentColor"
              fill="currentColor"
              stroke-width="0"
              viewBox="0 0 512 512"
              height="1em"
              width="1em"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path d="M294.1 256L167 129c-9.4-9.4-9.4-24.6 0-33.9s24.6-9.3 34 0L345 239c9.1 9.1 9.3 23.7.7 33.1L201.1 417c-4.7 4.7-10.9 7-17 7s-12.3-2.3-17-7c-9.4-9.4-9.4-24.6 0-33.9l127-127.1z"></path>
            </svg>
          </div>
        </div>
        {Groups.group3 && (
          <div class="color-picker">
            {Colors1.map((color) => (
              <div
                key={color.id}
                className={`color-picker__color ${
                  ColorStore.getState().Colors.nacrage === color.id
                    ? "selected"
                    : ""
                }`}
                style={{ backgroundColor: color.color }}
                onClick={() => setColor(color, "nacrage")}
              ></div>
            ))}
          </div>
        )}
      </div>
    </>
  );
}

export default Peintures;
