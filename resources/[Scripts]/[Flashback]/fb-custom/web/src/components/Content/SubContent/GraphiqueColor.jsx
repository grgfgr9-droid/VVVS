import React, { useState, useRef, useEffect } from "react";

function GraphiqueColor({ onColorChange }) {
  const [color, setColor] = useState({
    hex: "#22194D",
    rgb: { r: 34, g: 25, b: 77 },
    hsv: { h: 250, s: 0.67, v: 0.3 },
  });

  const [position, setPosition] = useState({ x: 50, y: 50 });

  const saturationRef = useRef(null);
  const hueRef = useRef(null);

  const hsvToRgb = (h, s, v) => {
    let r, g, b;
    const i = Math.floor(h * 6);
    const f = h * 6 - i;
    const p = v * (1 - s);
    const q = v * (1 - f * s);
    const t = v * (1 - (1 - f) * s);

    switch (i % 6) {
      case 0:
        r = v;
        g = t;
        b = p;
        break;
      case 1:
        r = q;
        g = v;
        b = p;
        break;
      case 2:
        r = p;
        g = v;
        b = t;
        break;
      case 3:
        r = p;
        g = q;
        b = v;
        break;
      case 4:
        r = t;
        g = p;
        b = v;
        break;
      case 5:
        r = v;
        g = p;
        b = q;
        break;
      default:
        r = 0;
        g = 0;
        b = 0;
    }

    return {
      r: Math.round(r * 255),
      g: Math.round(g * 255),
      b: Math.round(b * 255),
    };
  };

  const rgbToHex = (r, g, b) => {
    return (
      "#" +
      [r, g, b]
        .map((x) => {
          const hex = x.toString(16);
          return hex.length === 1 ? "0" + hex : hex;
        })
        .join("")
    );
  };

  const handleSaturationChange = (e) => {
    if (!saturationRef.current) return;

    const rect = saturationRef.current.getBoundingClientRect();
    const width = rect.width;
    const height = rect.height;

    let x = e.clientX - rect.left;
    let y = e.clientY - rect.top;

    x = Math.max(0, Math.min(x, width));
    y = Math.max(0, Math.min(y, height));

    const xPercent = (x / width) * 100;
    const yPercent = (y / height) * 100;

    setPosition({ x: xPercent, y: yPercent });

    const s = xPercent / 100;
    const v = 1 - yPercent / 100;
    const newHsv = { ...color.hsv, s, v };

    const newRgb = hsvToRgb(newHsv.h / 360, s, v);
    const newHex = rgbToHex(newRgb.r, newRgb.g, newRgb.b);

    setColor({
      hsv: newHsv,
      rgb: newRgb,
      hex: newHex,
    });

    onColorChange(newRgb);
  };

  const handleHueChange = (e) => {
    if (!hueRef.current) return;

    const rect = hueRef.current.getBoundingClientRect();
    const width = rect.width;

    let x = e.clientX - rect.left;

    x = Math.max(0, Math.min(x, width));

    const xPercent = (x / width) * 100;

    const h = (xPercent / 100) * 360;
    const newHsv = { ...color.hsv, h };

    const newRgb = hsvToRgb(h / 360, color.hsv.s, color.hsv.v);
    const newHex = rgbToHex(newRgb.r, newRgb.g, newRgb.b);

    setColor({
      hsv: newHsv,
      rgb: newRgb,
      hex: newHex,
    });
  };

  const handleInputChange = (e, channel) => {
    const value = parseInt(e.target.value, 10) || 0;
    const newRgb = {
      ...color.rgb,
      [channel]: Math.min(255, Math.max(0, value)),
    };
    const newHex = rgbToHex(newRgb.r, newRgb.g, newRgb.b);

    setColor({
      ...color,
      rgb: newRgb,
      hex: newHex,
    });
  };

  const handleHexChange = (e) => {
    let hex = e.target.value;
    if (!hex.startsWith("#")) hex = "#" + hex;

    if (!/^#[0-9A-Fa-f]{6}$/.test(hex)) return;

    const r = parseInt(hex.slice(1, 3), 16);
    const g = parseInt(hex.slice(3, 5), 16);
    const b = parseInt(hex.slice(5, 7), 16);

    setColor({
      ...color,
      rgb: { r, g, b },
      hex: hex,
    });
  };

  const startSaturationDrag = (e) => {
    handleSaturationChange(e);

    const moveHandler = (e) => handleSaturationChange(e);
    const upHandler = () => {
      document.removeEventListener("mousemove", moveHandler);
      document.removeEventListener("mouseup", upHandler);
    };

    document.addEventListener("mousemove", moveHandler);
    document.addEventListener("mouseup", upHandler);
  };

  const startHueDrag = (e) => {
    handleHueChange(e);

    const moveHandler = (e) => handleHueChange(e);
    const upHandler = () => {
      document.removeEventListener("mousemove", moveHandler);
      document.removeEventListener("mouseup", upHandler);
    };

    document.addEventListener("mousemove", moveHandler);
    document.addEventListener("mouseup", upHandler);
  };

  return (
    <>
      <div
        className="sketch-picker"
        style={{
          width: "200px",
          padding: "10px 10px 0px",
          boxSizing: "initial",
          background: "rgb(255, 255, 255)",
          borderRadius: "4px",
          boxShadow:
            "rgba(0, 0, 0, 0.15) 0px 0px 0px 1px, rgba(0, 0, 0, 0.15) 0px 8px 16px",
        }}
      >
        <div
          style={{
            width: "100%",
            paddingBottom: "75%",
            position: "relative",
            overflow: "hidden",
          }}
          ref={saturationRef}
          onMouseDown={startSaturationDrag}
        >
          <div
            style={{
              position: "absolute",
              inset: "0px",
              background: `hsl(${color.hsv.h}, 100%, 50%)`,
            }}
          >
            <style>
              {`
                .saturation-white {
                  background: -webkit-linear-gradient(to right, #fff, rgba(255, 255, 255, 0));
                  background: linear-gradient(to right, #fff, rgba(255, 255, 255, 0));
                }

                .saturation-black {
                  background: -webkit-linear-gradient(to top, #000, rgba(0, 0, 0, 0));
                  background: linear-gradient(to top, #000, rgba(0, 0, 0, 0));
                }
              `}
            </style>
            <div
              className="saturation-white"
              style={{
                position: "absolute",
                inset: "0px",
              }}
            >
              <div
                className="saturation-black"
                style={{
                  position: "absolute",
                  inset: "0px",
                }}
              ></div>
              <div
                style={{
                  position: "absolute",
                  top: `${position.y}%`,
                  left: `${position.x}%`,
                  cursor: "default",
                }}
              >
                <div
                  style={{
                    width: "4px",
                    height: "4px",
                    boxShadow:
                      "rgb(255, 255, 255) 0px 0px 0px 1.5px, rgba(0, 0, 0, 0.3) 0px 0px 1px 1px inset, rgba(0, 0, 0, 0.4) 0px 0px 1px 2px",
                    borderRadius: "50%",
                    transform: "translate(-2px, -2px)",
                  }}
                ></div>
              </div>
            </div>
          </div>
        </div>

        <div
          className="flexbox-fix"
          style={{
            display: "flex",
          }}
        >
          <div
            style={{
              padding: "4px 0px",
              flex: "1 1 0%",
            }}
          >
            <div
              ref={hueRef}
              style={{
                position: "relative",
                height: "10px",
                overflow: "hidden",
              }}
              onMouseDown={startHueDrag}
            >
              <div
                style={{
                  position: "absolute",
                  inset: "0px",
                }}
              >
                <div
                  className="hue-horizontal"
                  style={{
                    padding: "0px 2px",
                    position: "relative",
                    height: "100%",
                  }}
                >
                  <style>
                    {`
                      .hue-horizontal {
                        background: linear-gradient(to right, #f00 0%, #ff0 17%, #0f0 33%, #0ff 50%, #00f 67%, #f0f 83%, #f00 100%);
                        background: -webkit-linear-gradient(to right, #f00 0%, #ff0 17%, #0f0 33%, #0ff 50%, #00f 67%, #f0f 83%, #f00 100%);
                      }

                      .hue-vertical {
                        background: linear-gradient(to top, #f00 0%, #ff0 17%, #0f0 33%,
                          #0ff 50%, #00f 67%, #f0f 83%, #f00 100%);
                        background: -webkit-linear-gradient(to top, #f00 0%, #ff0 17%,
                          #0f0 33%, #0ff 50%, #00f 67%, #f0f 83%, #f00 100%);
                      }
                    `}
                  </style>
                  <div
                    style={{
                      position: "absolute",
                      left: `${(color.hsv.h / 360) * 100}%`,
                    }}
                  >
                    <div
                      style={{
                        marginTop: "1px",
                        width: "4px",
                        borderRadius: "1px",
                        height: "8px",
                        boxShadow: "rgba(0, 0, 0, 0.6) 0px 0px 2px",
                        background: "rgb(255, 255, 255)",
                        transform: "translateX(-2px)",
                      }}
                    ></div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <div
            style={{
              width: "24px",
              height: "10px",
              position: "relative",
              marginTop: "4px",
              marginLeft: "4px",
              borderRadius: "3px",
            }}
          >
            <div
              style={{
                position: "absolute",
                inset: "0px",
                background:
                  'url("data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAAXNSR0IArs4c6QAAADFJREFUOE9jZGBgEGHAD97gk2YcNYBhmIQBgWSAP52AwoAQwJvQRg1gACckQoC2gQgAIF8IscwEtKYAAAAASUVORK5CYII=") left center',
              }}
            ></div>
            <div
              style={{
                position: "absolute",
                inset: "0px",
                borderRadius: "2px",
                background: color.hex,
                boxShadow:
                  "rgba(0, 0, 0, 0.15) 0px 0px 0px 1px inset, rgba(0, 0, 0, 0.25) 0px 0px 4px inset",
              }}
            ></div>
          </div>
        </div>
      </div>
    </>
  );
}

export default GraphiqueColor;
