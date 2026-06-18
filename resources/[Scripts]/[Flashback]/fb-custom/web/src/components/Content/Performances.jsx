import React, { useState, useEffect } from "react";
import usePerformanceStore from "../../store/Performance";
import SideBarStore from "../../store/SideBar";
import PriceStore from "../../store/price";

function Performances() {
  const {
    moteurValue,
    freinsValue,
    transmissionValue,
    suspensionValue,
    turboChecked,
    moteurMaxValue,
    freinsMaxValue,
    transmissionMaxValue,
    suspensionMaxValue,
    setMoteurValue,
    setFreinsValue,
    setTransmissionValue,
    setSuspensionValue,
    setTurboChecked,
  } = usePerformanceStore();

  const [componentPrices, setComponentPrices] = useState({
    moteur: 0,
    freins: 0,
    transmission: 0,
    suspension: 0,
  });

  const [defaultValues, setDefaultValues] = useState({
    moteur: moteurValue,
    freins: freinsValue,
    transmission: transmissionValue,
    suspension: suspensionValue,
  });

  useEffect(() => {
    setDefaultValues({
      moteur: moteurValue,
      freins: freinsValue,
      transmission: transmissionValue,
      suspension: suspensionValue,
    });
  }, []);

  const handleChange = (type, e) => {
    const inputValue = parseInt(e.target.value);
    const defaultValue = defaultValues[type];

    switch (type) {
      case "moteur":
        setMoteurValue(inputValue);
        break;
      case "freins":
        setFreinsValue(inputValue);
        break;
      case "transmission":
        setTransmissionValue(inputValue);
        break;
      case "suspension":
        setSuspensionValue(inputValue);
        break;
    }

    if (window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/setCustom", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          type: type === "moteur" ? "engine" : type,
          level: inputValue,
        }),
      });
    }

    const newPrice = Math.max(
      0,
      (inputValue - defaultValue) * PriceStore.getState().pricePerfomances
    );

    const priceDifference = newPrice - componentPrices[type];

    setComponentPrices((prev) => ({
      ...prev,
      [type]: newPrice,
    }));

    SideBarStore.setState((state) => ({
      currentBalance: state.currentBalance + priceDifference,
    }));
  };

  const handleTurboChange = (e) => {
    const isChecked = e.target.checked;
    const priceChange = isChecked
      ? PriceStore.getState().pricePerfomances + 250
      : -PriceStore.getState().pricePerfomances - 250;

    SideBarStore.setState((state) => ({
      currentBalance: state.currentBalance + priceChange,
    }));

    setTurboChecked(isChecked);
    fetch("https://" + GetParentResourceName() + "/setCustom", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        type: "turbo",
        state: isChecked,
      }),
    });
  };

  const checkMaxValues = () => {
    return (
      moteurMaxValue === -1 &&
      freinsMaxValue === -1 &&
      suspensionMaxValue === -1 &&
      transmissionMaxValue === -1
    );
  };

  const renderSlider = (type, value, maxValue, title) => {
    if (maxValue === -1) return null;

    return (
      <div>
        <div className="title">{title}</div>
        <div className="slider">
          <div className="slider-label">
            <label>Aucun</label>
            <label>{value}</label>
            <label>{maxValue}</label>
          </div>
          <div className="slider-main">
            <svg
              viewBox="0 0 14 15"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
              className="label-arrow"
              style={{ cursor: "pointer" }}
              onClick={() => {
                if (value > -1) {
                  const e = {
                    target: {
                      value: value - 1,
                    },
                  };
                  handleChange(type, e);
                }
              }}
            >
              <path
                d="M9.82452 11.9596C10.0578 12.1969 10.0586 12.5824 9.82633 12.8207C9.61519 13.0374 9.28411 13.0577 9.0504 12.8814L8.98343 12.8226L4.17548 7.93189C3.96279 7.71554 3.94344 7.37609 4.11744 7.13734L4.17544 7.06896L8.98339 2.17745C9.21664 1.94015 9.59402 1.94095 9.8263 2.17924C10.0375 2.39586 10.056 2.73417 9.8824 2.97218L9.82455 3.04035L5.44095 7.50065L9.82452 11.9596Z"
                fill="white"
              ></path>
            </svg>
            <input
              className="slider-input"
              type="range"
              min="-1"
              max={maxValue}
              value={value}
              onChange={(e) => handleChange(type, e)}
            />
            <svg
              viewBox="0 0 14 15"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
              className="label-arrow"
              style={{ cursor: "pointer" }}
              onClick={() => {
                if (value < maxValue) {
                  const e = {
                    target: {
                      value: value + 1,
                    },
                  };
                  handleChange(type, e);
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
    );
  };

  return (
    <div>
      {renderSlider(
        "moteur",
        moteurValue,
        moteurMaxValue,
        "Amélioration moteur"
      )}
      {renderSlider(
        "freins",
        freinsValue,
        freinsMaxValue,
        "Amélioration freins"
      )}
      {renderSlider(
        "transmission",
        transmissionValue,
        transmissionMaxValue,
        "Amélioration transmission"
      )}
      {renderSlider(
        "suspension",
        suspensionValue,
        suspensionMaxValue,
        "Amélioration suspension"
      )}

      {checkMaxValues() && <div>⚠️ Aucune amélioration disponible ⚠️</div>}

      <div>
        <div className="title">Turbo</div>
        <input
          type="checkbox"
          checked={turboChecked}
          onChange={handleTurboChange}
        />
      </div>
    </div>
  );
}

export default Performances;
