import ExteriorStore from "../../../store/exterior";
import PriceStore from "../../../store/price";
import SideBarStore from "../../../store/SideBar";
import { useState, useEffect } from "react";

function Habillage() {
  const {} = ExteriorStore();
  const {} = SideBarStore();

  const [defaultValues, setDefaultValues] = useState({
    frontBumper: 0,
    backBumper: 0,
    BasCaisse: 0
  });

  useEffect(() => {
    setDefaultValues({
      frontBumper: ExteriorStore.getState().habillage.frontBumperValue,
      backBumper: ExteriorStore.getState().habillage.backBumperValue,
      BasCaisse: ExteriorStore.getState().habillage.BasCaisseValue
    });
  }, []);

  const setCustom = (type, e) => {
    const inputValue = parseInt(e.target.value);
    
    const prixModification = PriceStore.getState().priceAll;
    
    const currentPrice = SideBarStore.getState().currentBalance;
    
    const appliedPrice = ExteriorStore.getState().habillage[`${type}Price`] || 0;

    if (inputValue === defaultValues[type]) {
      if (appliedPrice > 0) {
        SideBarStore.setState(() => ({
          currentBalance: currentPrice - appliedPrice
        }));
      }
      
      ExteriorStore.setState((state) => ({
        habillage: {
          ...state.habillage,
          [`${type}Price`]: 0
        }
      }));
    }
    else if (appliedPrice === 0) {
      SideBarStore.setState(() => ({
        currentBalance: currentPrice + prixModification
      }));
      
      ExteriorStore.setState((state) => ({
        habillage: {
          ...state.habillage,
          [`${type}Price`]: prixModification
        }
      }));
    }

    switch (type) {
      case "frontBumper":
        ExteriorStore.setState((state) => ({
          habillage: {
            ...state.habillage,
            frontBumperValue: e.target.value,
          },
        }));
        break;
      case "backBumper":
        ExteriorStore.setState((state) => ({
          habillage: {
            ...state.habillage,
            backBumperValue: e.target.value,
          },
        }));
        break;
      case "BasCaisse":
        ExteriorStore.setState((state) => ({
          habillage: {
            ...state.habillage,
            BasCaisseValue: e.target.value,
          },
        }));
        break;
    }

    if (window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/setCustom", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          type: type,
          level: parseInt(e.target.value),
        }),
      });
    }
  };

  return (
    <>
      <div>
        <div>
          <div class="title">Pare chocs avant</div>
          <div class="slider">
            <div class="slider-label">
              <label>Aucun</label>
              <label>
                {ExteriorStore.getState().habillage.frontBumperValue}
              </label>
              <label>
                {ExteriorStore.getState().habillage.frontBumperMaxValue}
              </label>
            </div>
            <div class="slider-main">
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                class="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  const currentValue =
                    ExteriorStore.getState().habillage.frontBumperValue;
                  if (currentValue > -1) {
                    ExteriorStore.setState((state) => ({
                      habillage: {
                        ...state.habillage,
                        frontBumperValue: currentValue - 1,
                      },
                    }));
                    fetch("https://" + GetParentResourceName() + "/setCustom", {
                      method: "POST",
                      headers: {
                        "Content-Type": "application/json",
                      },
                      body: JSON.stringify({
                        type: "frontBumper",
                        level: parseInt(ExteriorStore.getState().habillage.frontBumperValue),
                      }),
                    });
                  }
                }}
              >
                <path
                  d="M9.82452 11.9596C10.0578 12.1969 10.0586 12.5824 9.82633 12.8207C9.61519 13.0374 9.28411 13.0577 9.0504 12.8814L8.98343 12.8226L4.17548 7.93189C3.96279 7.71554 3.94344 7.37609 4.11744 7.13734L4.17544 7.06896L8.98339 2.17745C9.21664 1.94015 9.59402 1.94095 9.8263 2.17924C10.0375 2.39586 10.056 2.73417 9.8824 2.97218L9.82455 3.04035L5.44095 7.50065L9.82452 11.9596Z"
                  fill="white"
                ></path>
              </svg>
              <input
                class="slider-input"
                type="range"
                min="-1"
                max={ExteriorStore.getState().habillage.frontBumperMaxValue}
                value={ExteriorStore.getState().habillage.frontBumperValue}
                onChange={(e) => {
                  setCustom("frontBumper", e);
                }}
              />
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                class="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  const currentValue =
                    ExteriorStore.getState().habillage.frontBumperValue;
                  if (
                    currentValue <
                    ExteriorStore.getState().habillage.frontBumperMaxValue
                  ) {
                    ExteriorStore.setState((state) => ({
                      habillage: {
                        ...state.habillage,
                        frontBumperValue: currentValue + 1,
                      },
                    }));
                    fetch("https://" + GetParentResourceName() + "/setCustom", {
                      method: "POST",
                      headers: {
                        "Content-Type": "application/json",
                      },
                      body: JSON.stringify({
                        type: "frontBumper",
                        level: parseInt(ExteriorStore.getState().habillage.frontBumperValue),
                      }),
                    });
                  }
                }}
              >
                <path
                  d="M4.17548 3.04038C3.94222 2.80311 3.9414 2.41757 4.17367 2.17927C4.38481 1.96263 4.71589 1.94225 4.9496 2.11861L5.01657 2.17742L9.82452 7.06811C10.0372 7.28446 10.0566 7.62391 9.88256 7.86266L9.82455 7.93104L5.01661 12.8225C4.78336 13.0598 4.40598 13.059 4.1737 12.8208C3.96254 12.6041 3.94399 12.2658 4.1176 12.0278L4.17545 11.9597L8.55905 7.49935L4.17548 3.04038Z"
                  fill="white"
                ></path>
              </svg>
            </div>
          </div>
        </div>
        <div>
          <div class="title">Pare chocs arrière</div>
          <div class="slider">
            <div class="slider-label">
              <label>Aucun</label>
              <label>
                {ExteriorStore.getState().habillage.backBumperValue}
              </label>
              <label>
                {ExteriorStore.getState().habillage.backBumperMaxValue}
              </label>
            </div>
            <div class="slider-main">
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                class="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  const currentValue =
                    ExteriorStore.getState().habillage.backBumperValue;
                  if (currentValue > -1) {
                    ExteriorStore.setState((state) => ({
                      habillage: {
                        ...state.habillage,
                        backBumperValue: currentValue - 1,
                      },
                    }));
                    if (window.invokeNative) {
                      fetch("https://" + GetParentResourceName() + "/setCustom", {
                        method: "POST",
                        headers: {
                          "Content-Type": "application/json",
                        },
                        body: JSON.stringify({
                          type: "backBumper",
                          level: parseInt(ExteriorStore.getState().habillage.backBumperValue),
                        }),
                      });
                    }
                  }
                }}
              >
                <path
                  d="M9.82452 11.9596C10.0578 12.1969 10.0586 12.5824 9.82633 12.8207C9.61519 13.0374 9.28411 13.0577 9.0504 12.8814L8.98343 12.8226L4.17548 7.93189C3.96279 7.71554 3.94344 7.37609 4.11744 7.13734L4.17544 7.06896L8.98339 2.17745C9.21664 1.94015 9.59402 1.94095 9.8263 2.17924C10.0375 2.39586 10.056 2.73417 9.8824 2.97218L9.82455 3.04035L5.44095 7.50065L9.82452 11.9596Z"
                  fill="white"
                ></path>
              </svg>
              <input
                class="slider-input"
                type="range"
                min="-1"
                max={ExteriorStore.getState().habillage.backBumperMaxValue}
                value={ExteriorStore.getState().habillage.backBumperValue}
                onChange={(e) => {
                  setCustom("backBumper", e);
                }}
              />
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                class="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  const currentValue =
                    ExteriorStore.getState().habillage.backBumperValue;
                  if (
                    currentValue <
                    ExteriorStore.getState().habillage.backBumperMaxValue
                  ) {
                    ExteriorStore.setState((state) => ({
                      habillage: {
                        ...state.habillage,
                        backBumperValue: currentValue + 1,
                      },
                    }));
                    if (window.invokeNative) {
                      fetch("https://" + GetParentResourceName() + "/setCustom", {
                        method: "POST",
                        headers: {
                          "Content-Type": "application/json",
                        },
                        body: JSON.stringify({
                          type: "backBumper",
                          level: parseInt(ExteriorStore.getState().habillage.backBumperValue),
                        }),
                      });
                    }
                  }
                }}
              >
                <path
                  d="M4.17548 3.04038C3.94222 2.80311 3.9414 2.41757 4.17367 2.17927C4.38481 1.96263 4.71589 1.94225 4.9496 2.11861L5.01657 2.17742L9.82452 7.06811C10.0372 7.28446 10.0566 7.62391 9.88256 7.86266L9.82455 7.93104L5.01661 12.8225C4.78336 13.0598 4.40598 13.059 4.1737 12.8208C3.96254 12.6041 3.94399 12.2658 4.1176 12.0278L4.17545 11.9597L8.55905 7.49935L4.17548 3.04038Z"
                  fill="white"
                ></path>
              </svg>
            </div>
          </div>
        </div>
        <div>
          <div class="title">Bas de caisse</div>
          <div class="slider">
            <div class="slider-label">
              <label>Aucun</label>
              <label>{ExteriorStore.getState().habillage.BasCaisseValue}</label>
              <label>
                {ExteriorStore.getState().habillage.BasCaisseMaxValue}
              </label>
            </div>
            <div class="slider-main">
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                class="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  const currentValue =
                    ExteriorStore.getState().habillage.BasCaisseValue;
                  if (currentValue > -1) {
                    ExteriorStore.setState((state) => ({
                      habillage: {
                        ...state.habillage,
                        BasCaisseValue: currentValue - 1,
                      },
                    }));
                    if (window.invokeNative) {
                      fetch("https://" + GetParentResourceName() + "/setCustom", {
                        method: "POST",
                        headers: {
                          "Content-Type": "application/json",
                        },
                        body: JSON.stringify({
                          type: "BasCaisse",
                          level: parseInt(ExteriorStore.getState().habillage.BasCaisseValue),
                        }),
                      });
                    }
                  }
                }}
              >
                <path
                  d="M9.82452 11.9596C10.0578 12.1969 10.0586 12.5824 9.82633 12.8207C9.61519 13.0374 9.28411 13.0577 9.0504 12.8814L8.98343 12.8226L4.17548 7.93189C3.96279 7.71554 3.94344 7.37609 4.11744 7.13734L4.17544 7.06896L8.98339 2.17745C9.21664 1.94015 9.59402 1.94095 9.8263 2.17924C10.0375 2.39586 10.056 2.73417 9.8824 2.97218L9.82455 3.04035L5.44095 7.50065L9.82452 11.9596Z"
                  fill="white"
                ></path>
              </svg>
              <input
                class="slider-input"
                type="range"
                min="-1"
                max={ExteriorStore.getState().habillage.BasCaisseMaxValue}
                value={ExteriorStore.getState().habillage.BasCaisseValue}
                onChange={(e) => {
                  setCustom("BasCaisse", e);
                }}
              />
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                class="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  const currentValue =
                    ExteriorStore.getState().habillage.BasCaisseValue;
                  if (
                    currentValue <
                    ExteriorStore.getState().habillage.BasCaisseMaxValue
                  ) {
                    ExteriorStore.setState((state) => ({
                      habillage: {
                        ...state.habillage,
                        BasCaisseValue: currentValue + 1,
                      },
                    }));
                    if (window.invokeNative) {
                      fetch("https://" + GetParentResourceName() + "/setCustom", {
                        method: "POST",
                        headers: {
                          "Content-Type": "application/json",
                        },
                        body: JSON.stringify({
                          type: "BasCaisse",
                          level: parseInt(ExteriorStore.getState().habillage.BasCaisseValue),
                        }),
                      });
                    }
                  }
                }}
              >
                <path
                  d="M4.17548 3.04038C3.94222 2.80311 3.9414 2.41757 4.17367 2.17927C4.38481 1.96263 4.71589 1.94225 4.9496 2.11861L5.01657 2.17742L9.82452 7.06811C10.0372 7.28446 10.0566 7.62391 9.88256 7.86266L9.82455 7.93104L5.01661 12.8225C4.78336 13.0598 4.40598 13.059 4.1737 12.8208C3.96254 12.6041 3.94399 12.2658 4.1176 12.0278L4.17545 11.9597L8.55905 7.49935L4.17548 3.04038Z"
                  fill="white"
                ></path>
              </svg>
            </div>
          </div>
        </div>
      </div>
    </>
  );
}

export default Habillage;
