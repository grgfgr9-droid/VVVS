import WheelStore from "../../../store/wheel";
import SideBarStore from "../../../store/SideBar";
import { useState, useEffect } from "react";
import PriceStore from "../../../store/price";

function Modele() {
  const {} = WheelStore();
  const {} = SideBarStore();

  const [defaultValues, setDefaultValues] = useState({
    types: 0,
    wheel: -1
  });

  const [types, setTypes] = useState(WheelStore.getState().types || 0);
  const [wheels, setWheels] = useState([]);
  const [selectedWheel, setSelectedWheel] = useState(-1);
  const {allWheels} = WheelStore();

  useEffect(() => {
    setDefaultValues({
      types: WheelStore.getState().types,
      wheel: WheelStore.getState().wheelIndex
    });
  }, []);

  useEffect(() => {
    const wheelsForType = allWheels[types]?.wheels || [];
    setWheels(wheelsForType);
    
    if (selectedWheel >= wheelsForType.length && wheelsForType.length > 0) {
      const newWheelValue = wheelsForType.length - 1;
      setSelectedWheel(newWheelValue);
      
      WheelStore.setState((state) => ({
        wheelIndex: newWheelValue,
      }));
    }
  }, [types, selectedWheel]);

  const changeType = (type) => {
    const typeValue = parseInt(type);
    const prixModification = PriceStore.getState().priceAll;
    const currentPrice = SideBarStore.getState().currentBalance;
    const appliedPrice = WheelStore.getState().typesPrice || 0;

    if (typeValue === defaultValues.types) {
      if (appliedPrice > 0) {
        SideBarStore.setState(() => ({
          currentBalance: currentPrice - appliedPrice
        }));
      }
      
      WheelStore.setState((state) => ({
        typesPrice: 0
      }));
    }
    else if (appliedPrice === 0) {
      SideBarStore.setState(() => ({
        currentBalance: currentPrice + prixModification
      }));
      
      WheelStore.setState((state) => ({
        typesPrice: prixModification
      }));
    }

    setTypes(typeValue);
    
    WheelStore.setState((state) => ({
      types: typeValue,
    }));

    setSelectedWheel(0);

    if (window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/setCustom", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          type: "types",
          level: WheelStore.getState().types
        }),
      });
    }
  }

  const changeWheel = (wheelIndex) => {
    const wheelValue = parseInt(wheelIndex);
    const prixModification = PriceStore.getState().priceAll;
    const currentPrice = SideBarStore.getState().currentBalance;
    const appliedPrice = WheelStore.getState().wheelPrice || 0;

    if (wheelValue === defaultValues.wheel) {
      if (appliedPrice > 0) {
        SideBarStore.setState(() => ({
          currentBalance: currentPrice - appliedPrice
        }));
      }
      
      WheelStore.setState((state) => ({
        wheelPrice: 0
      }));
    }
    else if (appliedPrice === 0) {
      SideBarStore.setState(() => ({
        currentBalance: currentPrice + prixModification
      }));
      
      WheelStore.setState((state) => ({
        wheelPrice: prixModification
      }));
    }

    setSelectedWheel(wheelValue);
    
    WheelStore.setState((state) => ({
      wheelIndex: wheelValue,
    }));

    if (window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/setCustom", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          type: "wheel",
          level: wheelValue
        }),
      });
    }
  }

  return (
    <>
      <div>
        <div>
          <div className="title">Types de roue</div>
          <div className="slider">
            <div className="slider-label">
              <label>0</label>
              <label>{types}</label>
              <label>{allWheels.length - 1}</label>
            </div>
            <div className="slider-main">
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                className="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  if (types > 0) {
                    changeType(types - 1);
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
                min="0"
                max={allWheels.length - 1}
                value={types}
                onChange={(e) => {
                  changeType(e.target.value);
                }}
              />
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                className="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  if (types < allWheels.length - 1) {
                    changeType(types + 1);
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
          <div className="title">Roues avant</div>
          <div className="slider">
            <div className="slider-label">
              <label>-1</label>
              <label>{selectedWheel}</label>
              <label>{wheels.length > 0 ? wheels.length - 1 : 0}</label>
            </div>
            <div className="slider-main">
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                className="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  if (selectedWheel > -1) {
                    changeWheel(selectedWheel - 1);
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
                max={wheels.length > 0 ? wheels.length - 1 : 0}
                value={selectedWheel}
                onChange={(e) => {
                  changeWheel(e.target.value);
                }}
              />
              <svg
                viewBox="0 0 14 15"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
                className="label-arrow"
                cursor={"pointer"}
                onClick={() => {
                  if (selectedWheel < wheels.length - 1) {
                    changeWheel(selectedWheel + 1);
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

export default Modele;