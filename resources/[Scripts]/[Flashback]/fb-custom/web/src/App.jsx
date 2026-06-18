import React, { useState, useEffect, useRef, useCallback } from "react";
import "./App.css";
import Performances from "./components/Content/Performances";
import Exterior from "./components/Content/Exterior";
import Interior from "./components/Content/Interior";
import Colors from "./components/Content/Colors";
import Wheels from "./components/Content/Wheels";
import Extras from "./components/Content/Extras";
import SideBar from "./components/SideBar";
import SideBarStore from "./store/SideBar";
import usePerformanceStore from "./store/Performance";
import NeonStore from "./store/Neons";
import WheelStore from "./store/wheel";
import ExteriorStore from "./store/exterior";
import PriceStore from "./store/price";
import InteriorStructureStore from "./store/interior_structure";

function App() {
  const { selectedIndex } = SideBarStore();
  const [visible, setVisible] = useState(false);
  const [isHiding, setIsHiding] = useState(false);
  const [isRightMouseDown, setIsRightMouseDown] = useState(false);
  const [zoomLevel, setZoomLevel] = useState(1);
  const lastMousePos = useRef({ x: 0, y: 0 });
  const fetchCalled = useRef(false);
  const debounceTimeout = useRef(null);

  const {
    setMoteurMaxValue,
    setFreinsMaxValue,
    setTransmissionMaxValue,
    setSuspensionMaxValue,
    setTurboChecked,
    setMoteurValue,
    setFreinsValue,
    setTransmissionValue,
    setSuspensionValue,
  } = usePerformanceStore();

  React.useEffect(() => {
    if (!window.invokeNative) {
      setVisible(true);
      document.documentElement.style.setProperty(
        "--color-scheme",
        "light dark"
      );
      document.documentElement.style.setProperty("background-color", "#242424");
    }
  }, []);

  useEffect(() => {
    if (window.invokeNative) {
      fetch("https://" + GetParentResourceName() + "/log", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
      });
    }
  }, []);

  const renderContent = () => {
    switch (selectedIndex) {
      case 1:
        return <Performances />;
      case 2:
        return <Interior />;
      case 3:
        return <Exterior />;
      case 4:
        return <Colors />;
      case 5:
        return <Wheels />;
      case 6:
        return <Extras />;
      default:
        return <Performances />;
    }
  };

  useEffect(() => {
    const handleMessage = (event) => {
      if (event.data.type === "showMenu") {
        setIsHiding(false);
        setVisible(true);
        setMoteurMaxValue(event.data.mods.engineModCount - 1);
        setFreinsMaxValue(event.data.mods.brakeModCount - 1);
        setTransmissionMaxValue(event.data.mods.transmissionModCount - 1);
        setSuspensionMaxValue(event.data.mods.suspensionModCount - 1);
        setTurboChecked(event.data.mods.turbo);
        setMoteurValue(event.data.mods.currentEngineMod);
        setFreinsValue(event.data.mods.currentBrakeMod);
        setTransmissionValue(event.data.mods.currentTransmissionMod);
        setSuspensionValue(event.data.mods.currentSuspensionMod);
        SideBarStore.setState({ logo: event.data.logoShow });

        if (event.data.price) {
          PriceStore.setState(() => ({
            pricePerfomances: event.data.price.performances,
            priceAll: event.data.price.allPrice,
          }));
        }

        if (event.data.mods.currentNeons) {
          const neons = event.data.mods.currentNeons;

          NeonStore.setState((state) => ({
            check: {
              ...state.check,
              pos1: neons.front ? true : false,
              pos2: neons.left ? true : false,
              pos3: neons.right ? true : false,
              pos4: neons.back ? true : false,
            },
          }));
        }
        NeonStore.setState(() => ({
          WindowMaxValue: event.data.mods.MaxWindow - 1,
          WindowValue: event.data.mods.window,
        }));

        WheelStore.setState(() => ({
          types: event.data.mods.currentCategoryWheel,
        }));

        WheelStore.setState(() => ({
          allWheels: event.data.mods.totalWheels,
        }));

        if (event.data.mods.carrosserie) {
          const carrosserie = event.data.mods.carrosserie;
          ExteriorStore.setState((state) => ({
            front: {
              ...state.front,
              roofValue: carrosserie.currentRoof,
              roofMaxValue: carrosserie.MaxRoof - 1,
              PotValue: carrosserie.currentExaust,
              PotMaxValue: carrosserie.MaxExaust - 1,
              spoilerValue: carrosserie.currentSpoiler,
              spoilerMaxValue: carrosserie.MaxSpoiler - 1,
            },
          }));

          ExteriorStore.setState((state) => ({
            capot: {
              ...state.capot,
              capotValue: carrosserie.currentCapot,
              capotMaxValue: carrosserie.MaxCapot - 1,
              hornValue: carrosserie.currentHorn,
              hornMaxValue: carrosserie.MaxHorn - 1,
            },
          }));

          ExteriorStore.setState((state) => ({
            habillage: {
              ...state.carbody,
              frontBumperValue: carrosserie.currentFrontBumper,
              frontBumperMaxValue: carrosserie.MaxFrontBumper - 1,
              backBumperValue: carrosserie.currentBackBumper,
              backBumperMaxValue: carrosserie.MaxBackBumper - 1,
              BasCaisseValue: carrosserie.currentSideskirt,
              BasCaisseMaxValue: carrosserie.MaxSideskirt - 1,
            },
          }));

          ExteriorStore.setState((state) => ({
            plaque: {
              ...state.plaque,
              plaqueValue: carrosserie.currentPlate,
              plaqueMaxValue: carrosserie.MaxPlate,
            },
          }));

          // Interior roll cage (arceau)
          InteriorStructureStore.setState(() => ({
            rollcageValue: carrosserie.currentArceau,
            rollcageMaxValue: (carrosserie.MaxArceau && carrosserie.MaxArceau > 0) ? (carrosserie.MaxArceau - 1) : -1,
          }));
        }

        PriceStore.setState(() => ({
          price: event.data.mods.price,
        }));
      } else if (event.data.type === "hideMenu") {
        setIsHiding(true);
        setTimeout(() => {
          setVisible(false);
        }, 500);
      }
    };

    window.addEventListener("message", handleMessage);

    return () => {
      window.removeEventListener("message", handleMessage);
    };
  }, []);

  useEffect(() => {
    let isPressed = false;

    const handleKeyDown = (event) => {
      if (event.key === "e" || event.key === "E") {
        if (!isPressed) {
          isPressed = true;
          fetch("https://" + GetParentResourceName() + "/setCustom", {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
            },
            body: JSON.stringify({
              type: "hornSound",
              action: "start",
            }),
          });
        }
      }
    };

    const handleKeyUp = (event) => {
      if (event.key === "e" || event.key === "E") {
        if (isPressed) {
          isPressed = false;
          fetch("https://" + GetParentResourceName() + "/setCustom", {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
            },
            body: JSON.stringify({
              type: "hornSound",
              action: "stop",
            }),
          });
        }
      }
    };

    window.addEventListener("keydown", handleKeyDown);
    window.addEventListener("keyup", handleKeyUp);

    return () => {
      window.removeEventListener("keydown", handleKeyDown);
      window.removeEventListener("keyup", handleKeyUp);
    };
  }, []);

  useEffect(() => {
    const handleHkey = (event) => {
      if (event.key === "h" || event.key === "H") {
        fetch("https://" + GetParentResourceName() + "/setCustom", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            type: "light",
          }),
        });
      }
    };

    window.addEventListener("keydown", handleHkey);

    return () => {
      window.removeEventListener("keydown", handleHkey);
    };
  }, []);

  const preventContextMenu = useCallback((e) => e.preventDefault(), []);

  const handleMouseDown = (e) => {
    if (e.button === 2) {
      setIsRightMouseDown(true);
      lastMousePos.current = { x: e.clientX, y: e.clientY };

      if (window.invokeNative) {
        fetch("https://" + GetParentResourceName() + "/startCameraControl", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            x: e.clientX,
            y: e.clientY,
          }),
        });
      }

      e.preventDefault();
    }
  };

  const handleMouseUp = (e) => {
    if (e.button === 2 && isRightMouseDown) {
      setIsRightMouseDown(false);

      if (window.invokeNative) {
        fetch("https://" + GetParentResourceName() + "/stopCameraControl", {
          method: "POST",
        });
      }
    }
  };

  const handleMouseMove = (e) => {
    if (isRightMouseDown) {
      const deltaX = e.clientX - lastMousePos.current.x;
      const deltaY = e.clientY - lastMousePos.current.y;

      lastMousePos.current = { x: e.clientX, y: e.clientY };

      if (window.invokeNative) {
        fetch("https://" + GetParentResourceName() + "/updateCameraPosition", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            deltaX,
            deltaY,
          }),
        });
      }
    }
  };

  useEffect(() => {
    const handleWheel = (e) => {
      e.preventDefault();
      const delta = e.deltaY;
      if (window.invokeNative) {
        fetch(`https://${GetParentResourceName()}/updateCameraZoom`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            delta: delta,
          }),
        });
      }
    };

    document.addEventListener("wheel", handleWheel, { passive: false });

    return () => {
      document.removeEventListener("wheel", handleWheel);
    };
  }, []);

  useEffect(() => {
    document.addEventListener("mousedown", handleMouseDown);
    document.addEventListener("mouseup", handleMouseUp);
    document.addEventListener("mousemove", handleMouseMove);
    document.addEventListener("contextmenu", preventContextMenu);

    return () => {
      document.removeEventListener("mousedown", handleMouseDown);
      document.removeEventListener("mouseup", handleMouseUp);
      document.removeEventListener("mousemove", handleMouseMove);
      document.removeEventListener("contextmenu", preventContextMenu);
    };
  }, [isRightMouseDown, preventContextMenu]);

  const handleToggle = () => {
    if (visible) {
      setIsHiding(true);
      setTimeout(() => {
        setVisible(false);
      }, 500);
      if (window.invokeNative) {
        fetch("https://" + GetParentResourceName() + "/hideMenu");
        return;
      }
      SideBarStore.setState({ currentBalance: 0 });
    } else {
      setIsHiding(false);
      setVisible(true);
    }
  };

  const confirm = () => {
    if (visible) {
      setIsHiding(true);
      if (window.invokeNative) {
        fetch("https://" + GetParentResourceName() + "/confirm", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            price: SideBarStore.getState().currentBalance,
          }),
        });
      }
      setTimeout(() => {
        setVisible(false);
        SideBarStore.setState({ currentBalance: 0 });
      }, 500);
    } else {
      setIsHiding(false);
      setVisible(true);
    }
  };

  return (
    <>
      {visible && (
        <div className={`sidemenu vehiclecustoms ${isHiding ? "hidden" : ""}`}>
          <div className="gether" style={{ transform: `scale(${zoomLevel})` }}>
            <SideBar onClose={handleToggle} onConfirm={confirm} />
            <div className="content">{renderContent()}</div>
          </div>
        </div>
      )}
    </>
  );
}

export default App;
