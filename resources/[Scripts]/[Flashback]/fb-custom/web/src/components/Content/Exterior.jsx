import ExteriorStore from "../../store/exterior";
import Avant from "./SubContent/Avant";
import Capot from "./SubContent/Capot";
import Habillage from "./SubContent/Habillage";
import Plaque from "./SubContent/Plaque";

function Exterior() {
  const {options, selectedIndex} = ExteriorStore()

  const renderContent = () => {
    switch (selectedIndex) {
      case 1:
        return <Avant />;
      case 2:
        return <Capot />;
      case 3: 
        return <Habillage />;
      case 4:
        return <Plaque />;
      default:
        return <Habitacle />;
    }
  };
  return (
    <div>
      <div class="categories">
        {options.map((option) => (
          <div
            key={option.id}
            className={`accessory category ${
              selectedIndex === option.id ? "selected" : ""
            }`}
            onClick={() => ExteriorStore.setState({selectedIndex: option.id})}
          >
            <div className="icon">
              <img src={option.icon} alt={option.label} />
            </div>
            <div className="name">{option.label}</div>
          </div>
        ))}
      </div>
      {renderContent()}
    </div>
  );
}

export default Exterior;
