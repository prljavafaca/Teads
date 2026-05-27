const button = document.getElementById("myButton");

button.addEventListener("click", handleClick);

async function handleClick() {
    try {
        const creatives = await getPosts();
        const reviewedCreatives = creatives.map((creative) => {
            let status;

            if (creative.id % 3 === 0) {
                status = "rejected";
            } else if (creative.id % 2 === 0) {
                status = "approved";
            } else {
                status = "pending";
            }

            return {
                id: creative.id,
                title: status === "rejected" ? creative.title.toUpperCase() : creative.title,
                status,
            };
        });

        console.log(reviewedCreatives);
    } catch (error) {
        console.error("Failed to review ads:", error);
    }
}

async function getPosts() {
    const response = await fetch("https://jsonplaceholder.typicode.com/posts");

    if (!response.ok) {
        throw new Error(`Request failed with status ${response.status}`);
    }

    return response.json();
}