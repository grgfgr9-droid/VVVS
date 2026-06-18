import ColorStore from "../../store/Color";
import Neons from "./SubContent/Néons";
import Peintures from "./SubContent/Peintures";
import Phares from "./SubContent/Phares";
import Vitres from "./SubContent/Vitres";

function Colors() {
  const { Colors1, Groups, options, OptionselectedIndex } =
    ColorStore();
  const renderContent = () => {
    switch (OptionselectedIndex) {
      case 1:
        return <Peintures Groups={Groups} ColorStore={ColorStore} Colors1={Colors1}/>;
      case 2:
        return <Phares />;
      case 3:
        return <Neons />;
      case 4:
        return <Vitres />;
      default:
        return <Peintures Groups={Groups} ColorStore={ColorStore} Colors1={Colors1}/>;
    }
  };

  return (
    <>
      <div>
        <div class="categories">
          {options.map((option) => (
            <div
              key={option.id}
              className={`accessory category ${
                OptionselectedIndex === option.id ? "selected" : ""
              }`}
              onClick={() =>
                ColorStore.setState({ OptionselectedIndex: option.id })
              }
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
    </>
  );
}

export default Colors;
