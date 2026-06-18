import Habitacle from "./SubContent/Habitacle";
import InteriorStore from "../../store/interior";
import Structure from "./SubContent/Structure";

function Interior() {
  const { options, selectedIndex } = InteriorStore();

  const renderContent = () => {
    switch (selectedIndex) {
      case 1:
        return <Habitacle />;
      case 2:
        return <Structure />;
      default:
        return <Habitacle />;
    }
  };

  return (
    <div>
      <div className="categories">
        {options.map((option) => (
          <div
            key={option.id}
            className={`accessory category ${
              selectedIndex === option.id ? "selected" : ""
            }`}
            onClick={() => InteriorStore.setState({ selectedIndex: option.id })}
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

export default Interior;
