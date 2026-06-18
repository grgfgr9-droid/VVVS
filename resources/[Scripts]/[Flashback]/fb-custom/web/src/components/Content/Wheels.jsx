import WheelStore from "../../store/wheel";
import Modele from "./SubContent/Model";
import WheelPeinture from "./SubContent/WheelPeinture";

function Wheels() {
  const {options, selectedIndex} = WheelStore()

  const renderContent = () => {
    switch (selectedIndex) {
      case 1:
        return <Modele/>;
      case 2: 
        return <WheelPeinture />;
      default:
        return <Modele />;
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
            onClick={() => WheelStore.setState({selectedIndex: option.id})}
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

export default Wheels;
