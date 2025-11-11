const res = $request("https://abroad.hellogithub.com/v1/?sort_by=featured&page=1&rank_by=newest&tid=all");
const prefix = "https://i1.wp.com/avatars.githubusercontent.com/u/"
const toReplace = "https://img.hellogithub.com/github_avatar/"

if (res.status === 200) {
    const arr = JSON.parse(res.body).data.slice(0, 5)
    $render(
        <VStack spacing={10}>
            {arr.map(item => {
                return (<HStack>
                        <AsyncImage url={item.author_avatar.replace(toReplace, prefix).split(".png")[0].split(".jpeg")[0]} />
                        {item.full_name + " - " + item.title}
                        <Spacer />
                </HStack>)
            })}
        </VStack>
    );
} else {
    $render(
        <VStack spacing={10}>
            error: {res.status} {res.error}
        </VStack>
    );
}
