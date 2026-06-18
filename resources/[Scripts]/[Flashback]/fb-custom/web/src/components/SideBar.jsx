import logo from "../img/logo.svg";
import SideBarStore from "../store/SideBar";

function SideBar({ onClose, onConfirm }) {
  const { options, selectedIndex, DoorsOpened } = SideBarStore();

  const setSelectedIndex = (index) => {
    if (index.disabled) return;
    SideBarStore.setState({ selectedIndex: index.id });
  };

  function handleDoorState(newDoorsOpened) {
    const resourceName = GetParentResourceName();
    const endpoint = `https://${resourceName}/doors`;

    fetch(endpoint, {
      method: "POST",
      headers: {
        "Content-Type": "application/json; charset=UTF-8",
      },
      body: JSON.stringify({ doorsOpened: newDoorsOpened }),
    }).then((response) => response.json());
  }

  const handleConfirmClick = (event) => {
    event.preventDefault();
    event.stopPropagation();
    onConfirm();
  };

  return (
    <>
      <nav className="sidebar">
        <div className="logo">
          {SideBarStore.getState().logo && (
            <img src={logo} alt="logo" className="fb-icon" />
          )}
        </div>
        <ul className="nav_list">
          {options.map((option) => (
            <li
              key={option.id}
              className={`${selectedIndex === option.id ? "selected" : ""} ${
                option.disabled ? "disabled" : ""
              }`}
              onClick={() => setSelectedIndex(option)}
            >
              <span className="icon">
                <img src={option.icon} alt={option.label} />
              </span>
              <span className="label">{option.label}</span>
            </li>
          ))}
          <div className="bottom-btn">
            <div className="btn-doors">
              <div className="title">Portes</div>
              <input
                type="checkbox"
                checked={DoorsOpened}
                onChange={() => {
                  const newDoorsOpened = !DoorsOpened;
                  SideBarStore.getState().setDoorsOpened(newDoorsOpened);
                  handleDoorState(newDoorsOpened);
                }}
              />
            </div>
            <div className="btn-price">
              ${SideBarStore.getState().currentBalance}
            </div>
            <button
              className="submit"
              style={{
                backgroundColor: "var(--red)",
              }}
              onClick={onClose}
            >
              <svg
                viewBox="0 0 18 18"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  d="M13.4221 3.31515L13.3626 3.37053L3.59991 13.1323C3.48499 13.2472 3.40237 13.3529 3.34745 13.4498C2.40594 12.2318 1.85534 10.6806 1.85534 8.97254C1.85534 4.91249 4.91341 1.82718 8.97254 1.82718C10.676 1.82718 12.2097 2.37409 13.4221 3.31515ZM4.81695 14.863C4.90418 14.809 4.99603 14.7305 5.09664 14.629L14.8584 4.86726L14.8773 4.8488C15.6804 6.01092 16.1447 7.43427 16.1447 8.99977C16.1447 13.0543 13.0543 16.1724 8.99977 16.1724C7.41581 16.1724 5.97862 15.6947 4.81695 14.863ZM0 8.99977C0 13.9727 4.03143 17.9995 8.99977 17.9995C13.969 17.9995 18 13.9727 18 8.99977C18 4.02682 13.969 0 9.00023 0C4.03143 0 0 4.02682 0 8.99977Z"
                  fill="white"
                ></path>
              </svg>
              Annuler
            </button>
            <button
              className="submit"
              style={{
                backgroundColor: "var(--green)",
              }}
              onClick={handleConfirmClick}
            >
              <svg
                viewBox="0 0 18 12"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  fillRule="evenodd"
                  clipRule="evenodd"
                  d="M6.82507 9.5654L1.75025 4.57384C1.34985 4.18002 0.700688 4.18002 0.300295 4.57384C-0.100098 4.96766 -0.100098 5.60618 0.300295 6L6.1001 11.7046C6.30029 11.9015 6.56268 12 6.82507 12C7.08746 12 7.34985 11.9015 7.55005 11.7046L17.6997 1.72152C18.1001 1.3277 18.1001 0.68919 17.6997 0.295367C17.2993 -0.0984557 16.6501 -0.0984557 16.2498 0.295367L6.82507 9.5654Z"
                  fill="white"
                ></path>
              </svg>
              Valider
            </button>
          </div>
        </ul>
      </nav>
    </>
  );
}

export default SideBar;
