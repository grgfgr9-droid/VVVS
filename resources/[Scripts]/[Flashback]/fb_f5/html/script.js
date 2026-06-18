window.addEventListener('message', function(event) {
    if (event.data.type === 'clipboard') {
        const text = event.data.data;
        const tempElement = document.createElement('textarea');
        tempElement.value = text;
        document.body.appendChild(tempElement);
        tempElement.select();
        try {
            document.execCommand('copy');
        } catch (err) {
            // ouais
        }
        document.body.removeChild(tempElement);
    }
});
