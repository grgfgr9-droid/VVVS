import HabitacleStore from "../../../store/habitacle";

function Habitacle() {
  const { selectedColor, selectedColor2, Colors1 } = HabitacleStore();

  function setColor(color, type) {
    if (type === 1) {
      HabitacleStore.setState({ selectedColor: color.id });
    } else {
      HabitacleStore.setState({ selectedColor2: color.id });
    }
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

  return (
    <>
      <div>
        <div>
          <div className="title">Couleur (EN TEST)</div>
          <div className="color-picker">
            {Colors1.map((color) => (
              <div
                key={color.id}
                className={`color-picker__color ${
                  selectedColor === color.id ? "selected" : ""
                }`}
                style={{ backgroundColor: color.color }}
                onClick={() =>
                  setColor(color, 1)
                }
              ></div>
            ))}
          </div>
        </div>
        <div>
          <div className="title">Couleur du tableau de bord (EN TEST)</div>
          <div className="color-picker">
            {Colors1.map((color) => (
              <div
                key={color.id}
                className={`color-picker__color ${
                  selectedColor2 === color.id ? "selected" : ""
                }`}
                style={{ backgroundColor: color.color }}
                onClick={() =>
                  setColor(color, 2)
                }
              ></div>
            ))}
          </div>
        </div>
      </div>
    </>
  );
}

export default Habitacle;
