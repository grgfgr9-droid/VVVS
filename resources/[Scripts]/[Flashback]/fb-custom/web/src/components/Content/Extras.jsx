import React, { useEffect, useState } from "react";

function Extras() {
  const [extra10, setExtra10] = useState(false);
  const [extra12, setExtra12] = useState(false);

  useEffect(() => {
    const handleMessage = (event) => {
      if (event.data?.type === "showMenu" && event.data?.mods?.extras) {
        setExtra10(!!event.data.mods.extras.extra10);
        setExtra12(!!event.data.mods.extras.extra12);
      }
    };
    window.addEventListener("message", handleMessage);
    return () => window.removeEventListener("message", handleMessage);
  }, []);

  const toggleExtra = (id, state) => {
    fetch("https://" + GetParentResourceName() + "/setCustom", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ type: "extra", id, state }),
    });
  };

  return (
    <div className="extras-panel">
      <h2>Extras</h2>
      <div>
        <div>
          <div className="title">Extra 10</div>
          <input
            type="checkbox"
            checked={extra10}
            onChange={(e) => {
              setExtra10(e.target.checked);
              toggleExtra(10, e.target.checked);
            }}
          />
          <hr style={{ margin: "10px 0px" }} />
        </div>
        <div>
          <div className="title">Extra 12</div>
          <input
            type="checkbox"
            checked={extra12}
            onChange={(e) => {
              setExtra12(e.target.checked);
              toggleExtra(12, e.target.checked);
            }}
          />
          <hr style={{ margin: "10px 0px" }} />
        </div>
      </div>
    </div>
  );
}

export default Extras;
